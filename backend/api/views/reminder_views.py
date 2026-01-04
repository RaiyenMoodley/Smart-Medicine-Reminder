"""
Reminder history views.
"""
from rest_framework import status, generics
from rest_framework.permissions import IsAuthenticated
from django.utils import timezone
from datetime import datetime, timedelta
from ..models import ReminderHistory
from ..serializers import ReminderHistorySerializer


class ReminderHistoryListView(generics.ListCreateAPIView):
    """List and create reminder history records."""
    serializer_class = ReminderHistorySerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        queryset = ReminderHistory.objects.filter(
            schedule__user=self.request.user
        ).select_related('schedule', 'schedule__medicine')
        
        # Filter by schedule_id if provided
        schedule_id = self.request.query_params.get('schedule_id')
        if schedule_id:
            queryset = queryset.filter(schedule_id=schedule_id)
        
        # Filter by date range if provided
        date_from = self.request.query_params.get('date_from')
        date_to = self.request.query_params.get('date_to')
        
        if date_from:
            try:
                date_from_obj = datetime.strptime(date_from, '%Y-%m-%d').date()
                queryset = queryset.filter(scheduled_time__date__gte=date_from_obj)
            except ValueError:
                pass
        
        if date_to:
            try:
                date_to_obj = datetime.strptime(date_to, '%Y-%m-%d').date()
                queryset = queryset.filter(scheduled_time__date__lte=date_to_obj)
            except ValueError:
                pass
        
        return queryset
    
    def perform_create(self, serializer):
        serializer.save()

