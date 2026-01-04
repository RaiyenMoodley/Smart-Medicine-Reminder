"""
Serializers for the Medicine Reminder API.
"""
from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Medicine, MedicationSchedule, ReminderHistory, MedicineIdentificationLog
from .services.medicine_parser import MedicineParser

User = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    """User serializer."""
    
    class Meta:
        model = User
        fields = ['id', 'email', 'first_name', 'last_name', 'phone_number', 
                  'disclaimer_accepted_at', 'created_at']
        read_only_fields = ['id', 'created_at', 'disclaimer_accepted_at']


class UserRegistrationSerializer(serializers.ModelSerializer):
    """User registration serializer."""
    password = serializers.CharField(write_only=True, min_length=8)
    password_confirm = serializers.CharField(write_only=True)
    
    class Meta:
        model = User
        fields = ['email', 'password', 'password_confirm', 'first_name', 
                  'last_name', 'phone_number']
    
    def validate(self, attrs):
        if attrs['password'] != attrs['password_confirm']:
            raise serializers.ValidationError("Passwords do not match.")
        return attrs
    
    def create(self, validated_data):
        validated_data.pop('password_confirm')
        password = validated_data.pop('password')
        user = User.objects.create_user(password=password, **validated_data)
        return user


class MedicineSerializer(serializers.ModelSerializer):
    """Medicine serializer."""
    
    class Meta:
        model = Medicine
        fields = ['id', 'name', 'strength', 'form', 'manufacturer', 
                  'image_url', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']
    
    def validate_name(self, value):
        if not value or len(value.strip()) == 0:
            raise serializers.ValidationError("Medicine name is required.")
        return value.strip()
    
    def validate_form(self, value):
        if value and not MedicineParser.validate_form(value):
            raise serializers.ValidationError("Invalid medicine form.")
        return value


class MedicineIdentificationResponseSerializer(serializers.Serializer):
    """Serializer for medicine identification response."""
    identification_id = serializers.IntegerField()
    detected = serializers.DictField()
    confidence_score = serializers.IntegerField()
    raw_ocr_text = serializers.CharField()
    message = serializers.CharField()


class MedicineConfirmationSerializer(serializers.Serializer):
    """Serializer for confirming medicine identification."""
    identification_id = serializers.IntegerField()
    confirmed = serializers.BooleanField()
    corrections = serializers.DictField(required=False)
    
    def validate_corrections(self, value):
        """Validate correction data."""
        if value:
            parser = MedicineParser()
            if 'name' in value and value['name']:
                value['name'] = parser.normalize_name(value['name'])
            if 'strength' in value and value['strength']:
                value['strength'] = parser.normalize_strength(value['strength'])
            if 'form' in value and value['form']:
                if not parser.validate_form(value['form']):
                    raise serializers.ValidationError("Invalid medicine form.")
        return value


class MedicationScheduleSerializer(serializers.ModelSerializer):
    """Medication schedule serializer."""
    medicine = MedicineSerializer(read_only=True)
    medicine_id = serializers.IntegerField(write_only=True)
    
    class Meta:
        model = MedicationSchedule
        fields = ['id', 'medicine', 'medicine_id', 'dosage', 'frequency_per_day',
                  'reminder_times', 'start_date', 'end_date', 'is_active', 
                  'notes', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']
    
    def validate_dosage(self, value):
        if not MedicineParser.validate_dosage(value):
            raise serializers.ValidationError("Invalid dosage format.")
        return value
    
    def validate_reminder_times(self, value):
        if not MedicineParser.validate_reminder_times(value):
            raise serializers.ValidationError(
                "Invalid reminder times format. Use HH:MM format and limit to 10 times per day."
            )
        return value
    
    def validate(self, attrs):
        frequency = attrs.get('frequency_per_day')
        reminder_times = attrs.get('reminder_times', [])
        
        if frequency and reminder_times:
            if len(reminder_times) != frequency:
                raise serializers.ValidationError(
                    f"Number of reminder times ({len(reminder_times)}) must match "
                    f"frequency per day ({frequency})."
                )
        
        return attrs
    
    def create(self, validated_data):
        user = self.context['request'].user
        medicine_id = validated_data.pop('medicine_id')
        
        try:
            medicine = Medicine.objects.get(id=medicine_id, user=user)
        except Medicine.DoesNotExist:
            raise serializers.ValidationError("Medicine not found.")
        
        schedule = MedicationSchedule.objects.create(
            user=user,
            medicine=medicine,
            **validated_data
        )
        return schedule


class ReminderHistorySerializer(serializers.ModelSerializer):
    """Reminder history serializer."""
    schedule = MedicationScheduleSerializer(read_only=True)
    schedule_id = serializers.IntegerField(write_only=True)
    
    class Meta:
        model = ReminderHistory
        fields = ['id', 'schedule', 'schedule_id', 'scheduled_time', 'status',
                  'taken_at', 'notes', 'created_at']
        read_only_fields = ['id', 'created_at']
    
    def validate_status(self, value):
        valid_statuses = ['taken', 'missed', 'skipped']
        if value not in valid_statuses:
            raise serializers.ValidationError(f"Status must be one of: {valid_statuses}")
        return value
    
    def create(self, validated_data):
        user = self.context['request'].user
        schedule_id = validated_data.pop('schedule_id')
        
        try:
            schedule = MedicationSchedule.objects.get(id=schedule_id, user=user)
        except MedicationSchedule.DoesNotExist:
            raise serializers.ValidationError("Schedule not found.")
        
        reminder = ReminderHistory.objects.create(
            schedule=schedule,
            **validated_data
        )
        return reminder


class MedicineIdentificationLogSerializer(serializers.ModelSerializer):
    """Medicine identification log serializer."""
    
    class Meta:
        model = MedicineIdentificationLog
        fields = ['id', 'detected_name', 'detected_strength', 'detected_form',
                  'confidence_score', 'user_confirmed', 'user_corrected_name',
                  'user_corrected_strength', 'user_corrected_form', 'created_at']
        read_only_fields = ['id', 'created_at']

