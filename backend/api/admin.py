"""
Django admin configuration.
"""
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.contrib.auth import get_user_model
from .models import Medicine, MedicationSchedule, ReminderHistory, MedicineIdentificationLog

User = get_user_model()


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    """Custom user admin."""
    list_display = ['email', 'first_name', 'last_name', 'is_active', 'disclaimer_accepted_at', 'created_at']
    list_filter = ['is_active', 'is_staff', 'disclaimer_accepted_at']
    search_fields = ['email', 'first_name', 'last_name']
    ordering = ['-created_at']


@admin.register(Medicine)
class MedicineAdmin(admin.ModelAdmin):
    """Medicine admin."""
    list_display = ['name', 'strength', 'form', 'user', 'created_at']
    list_filter = ['form', 'created_at']
    search_fields = ['name', 'user__email']
    readonly_fields = ['created_at', 'updated_at']


@admin.register(MedicationSchedule)
class MedicationScheduleAdmin(admin.ModelAdmin):
    """Medication schedule admin."""
    list_display = ['medicine', 'dosage', 'frequency_per_day', 'is_active', 'user', 'start_date']
    list_filter = ['is_active', 'frequency_per_day', 'start_date']
    search_fields = ['medicine__name', 'user__email']
    readonly_fields = ['created_at', 'updated_at']


@admin.register(ReminderHistory)
class ReminderHistoryAdmin(admin.ModelAdmin):
    """Reminder history admin."""
    list_display = ['schedule', 'scheduled_time', 'status', 'taken_at', 'created_at']
    list_filter = ['status', 'scheduled_time']
    search_fields = ['schedule__medicine__name']
    readonly_fields = ['created_at']


@admin.register(MedicineIdentificationLog)
class MedicineIdentificationLogAdmin(admin.ModelAdmin):
    """Medicine identification log admin."""
    list_display = ['user', 'detected_name', 'confidence_score', 'user_confirmed', 'created_at']
    list_filter = ['user_confirmed', 'confidence_score', 'created_at']
    search_fields = ['detected_name', 'user__email']
    readonly_fields = ['created_at', 'updated_at', 'ocr_raw_text']

