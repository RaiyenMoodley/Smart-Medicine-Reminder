"""
Medication schedule views.
"""
from rest_framework import status, generics
from rest_framework.permissions import IsAuthenticated
from django.utils import timezone
from ..models import MedicationSchedule
from ..serializers import MedicationScheduleSerializer


class ScheduleListView(generics.ListCreateAPIView):
    """List and create medication schedules."""
    serializer_class = MedicationScheduleSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        queryset = MedicationSchedule.objects.filter(user=self.request.user)
        
        # Filter by is_active if provided
        is_active = self.request.query_params.get('is_active')
        if is_active is not None:
            queryset = queryset.filter(is_active=is_active.lower() == 'true')
        
        # Filter by medicine_id if provided
        medicine_id = self.request.query_params.get('medicine_id')
        if medicine_id:
            queryset = queryset.filter(medicine_id=medicine_id)
        
        return queryset.select_related('medicine')
    
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class ScheduleDetailView(generics.RetrieveUpdateDestroyAPIView):
    """Retrieve, update, or delete a medication schedule."""
    serializer_class = MedicationScheduleSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return MedicationSchedule.objects.filter(user=self.request.user).select_related('medicine')

