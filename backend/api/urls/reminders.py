"""
Reminder history URL routes.
"""
from django.urls import path
from ..views.reminder_views import ReminderHistoryListView

urlpatterns = [
    path('history/', ReminderHistoryListView.as_view(), name='reminder-history'),
    path('log/', ReminderHistoryListView.as_view(), name='reminder-log'),
]

