"""
Medicine-related views.
"""
import os
from rest_framework import status, generics
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.core.files.storage import default_storage
from django.core.files.base import ContentFile
from django.utils import timezone
from ..models import Medicine, MedicineIdentificationLog
from ..serializers import (
    MedicineSerializer, 
    MedicineIdentificationResponseSerializer,
    MedicineConfirmationSerializer
)
from ..services.ocr_service import OCRService
from ..services.medicine_parser import MedicineParser


class MedicineListView(generics.ListCreateAPIView):
    """List and create medicines."""
    serializer_class = MedicineSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Medicine.objects.filter(user=self.request.user)
    
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class MedicineDetailView(generics.RetrieveUpdateDestroyAPIView):
    """Retrieve, update, or delete a medicine."""
    serializer_class = MedicineSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Medicine.objects.filter(user=self.request.user)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def identify_medicine(request):
    """
    Identify medicine from uploaded image using OCR.
    
    Expected: multipart/form-data with 'image' field
    """
    if 'image' not in request.FILES:
        return Response(
            {'error': 'No image file provided.'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    image_file = request.FILES['image']
    
    # Validate file type
    allowed_types = ['image/jpeg', 'image/jpg', 'image/png', 'image/webp']
    if image_file.content_type not in allowed_types:
        return Response(
            {'error': 'Invalid file type. Allowed types: JPEG, PNG, WebP'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Validate file size (max 10MB)
    if image_file.size > 10 * 1024 * 1024:
        return Response(
            {'error': 'File size exceeds 10MB limit.'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    try:
        # Save uploaded file temporarily
        file_name = f"temp_{request.user.id}_{timezone.now().timestamp()}.jpg"
        file_path = default_storage.save(f"temp/{file_name}", ContentFile(image_file.read()))
        full_path = default_storage.path(file_path)
        
        # Extract text using OCR
        ocr_service = OCRService()
        ocr_text = ocr_service.extract_text(full_path)
        
        # Parse medicine information
        parsed_info, confidence_score = ocr_service.parse_medicine_info(ocr_text)
        
        # Create identification log
        identification_log = MedicineIdentificationLog.objects.create(
            user=request.user,
            image_path=file_path,
            ocr_raw_text=ocr_text,
            detected_name=parsed_info.get('name'),
            detected_strength=parsed_info.get('strength'),
            detected_form=parsed_info.get('form'),
            confidence_score=confidence_score,
            user_confirmed=False
        )
        
        # Clean up temporary file (optional - can be done via cron job)
        # For now, we'll keep it for reference
        
        # Prepare response
        response_data = {
            'identification_id': identification_log.id,
            'detected': {
                'name': parsed_info.get('name'),
                'strength': parsed_info.get('strength'),
                'form': parsed_info.get('form'),
                'manufacturer': parsed_info.get('manufacturer'),
            },
            'confidence_score': confidence_score,
            'raw_ocr_text': ocr_text[:500],  # Limit text length in response
            'message': 'Please review and confirm the detected information'
        }
        
        serializer = MedicineIdentificationResponseSerializer(data=response_data)
        serializer.is_valid()
        
        return Response(serializer.validated_data, status=status.HTTP_200_OK)
        
    except Exception as e:
        return Response(
            {'error': f'OCR processing failed: {str(e)}'},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR
        )


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def confirm_medicine(request):
    """
    Confirm or correct medicine identification and create Medicine record.
    """
    serializer = MedicineConfirmationSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    identification_id = serializer.validated_data['identification_id']
    confirmed = serializer.validated_data['confirmed']
    corrections = serializer.validated_data.get('corrections', {})
    
    try:
        identification_log = MedicineIdentificationLog.objects.get(
            id=identification_id,
            user=request.user
        )
    except MedicineIdentificationLog.DoesNotExist:
        return Response(
            {'error': 'Identification record not found.'},
            status=status.HTTP_404_NOT_FOUND
        )
    
    if not confirmed:
        return Response(
            {'message': 'Medicine identification not confirmed.'},
            status=status.HTTP_200_OK
        )
    
    # Use corrections if provided, otherwise use detected values
    medicine_data = {
        'name': corrections.get('name') or identification_log.detected_name,
        'strength': corrections.get('strength') or identification_log.detected_strength,
        'form': corrections.get('form') or identification_log.detected_form or 'other',
        'manufacturer': corrections.get('manufacturer'),
    }
    
    # Validate required fields
    if not medicine_data['name']:
        return Response(
            {'error': 'Medicine name is required.'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Parse and normalize data
    parser = MedicineParser()
    parsed_data = parser.parse_medicine_data(medicine_data)
    
    # Create medicine record
    medicine = Medicine.objects.create(
        user=request.user,
        **parsed_data
    )
    
    # Update identification log
    identification_log.user_confirmed = True
    identification_log.user_corrected_name = corrections.get('name')
    identification_log.user_corrected_strength = corrections.get('strength')
    identification_log.user_corrected_form = corrections.get('form')
    identification_log.save()
    
    return Response({
        'medicine': MedicineSerializer(medicine).data,
        'message': 'Medicine confirmed and saved'
    }, status=status.HTTP_201_CREATED)

