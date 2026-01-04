"""
Models for the Medicine Reminder application.
"""
from django.db import models
from django.contrib.auth.models import AbstractBaseUser, BaseUserManager, PermissionsMixin
from django.core.validators import MinValueValidator, MaxValueValidator
import json


class UserManager(BaseUserManager):
    """Custom user manager."""
    
    def create_user(self, email, password=None, **extra_fields):
        """Create and save a regular user."""
        if not email:
            raise ValueError('The Email field must be set')
        email = self.normalize_email(email)
        user = self.model(email=email, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user
    
    def create_superuser(self, email, password=None, **extra_fields):
        """Create and save a superuser."""
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        
        if extra_fields.get('is_staff') is not True:
            raise ValueError('Superuser must have is_staff=True.')
        if extra_fields.get('is_superuser') is not True:
            raise ValueError('Superuser must have is_superuser=True.')
        
        return self.create_user(email, password, **extra_fields)


class User(AbstractBaseUser, PermissionsMixin):
    """Custom user model."""
    email = models.EmailField(unique=True, db_index=True)
    first_name = models.CharField(max_length=150)
    last_name = models.CharField(max_length=150)
    phone_number = models.CharField(max_length=20, blank=True, null=True)
    is_active = models.BooleanField(default=True)
    is_staff = models.BooleanField(default=False)
    disclaimer_accepted_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    objects = UserManager()
    
    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['first_name', 'last_name']
    
    class Meta:
        db_table = 'users'
        indexes = [
            models.Index(fields=['email']),
        ]
    
    def __str__(self):
        return self.email


class Medicine(models.Model):
    """Medicine model."""
    FORM_CHOICES = [
        ('tablet', 'Tablet'),
        ('capsule', 'Capsule'),
        ('syrup', 'Syrup'),
        ('injection', 'Injection'),
        ('cream', 'Cream'),
        ('drops', 'Drops'),
        ('spray', 'Spray'),
        ('other', 'Other'),
    ]
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='medicines')
    name = models.CharField(max_length=200)
    strength = models.CharField(max_length=50, blank=True, null=True)  # e.g., "500mg"
    form = models.CharField(max_length=20, choices=FORM_CHOICES, default='tablet')
    manufacturer = models.CharField(max_length=200, blank=True, null=True)
    image_url = models.URLField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'medicines'
        indexes = [
            models.Index(fields=['user']),
            models.Index(fields=['name']),
        ]
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.name} ({self.strength})" if self.strength else self.name


class MedicationSchedule(models.Model):
    """Medication schedule model."""
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='schedules')
    medicine = models.ForeignKey(Medicine, on_delete=models.CASCADE, related_name='schedules')
    dosage = models.CharField(max_length=100)  # e.g., "1 tablet", "5ml"
    frequency_per_day = models.IntegerField(
        validators=[MinValueValidator(1), MaxValueValidator(10)]  # Safety limit
    )
    reminder_times = models.JSONField()  # Array of time strings, e.g., ["08:00", "20:00"]
    start_date = models.DateField()
    end_date = models.DateField(null=True, blank=True)
    is_active = models.BooleanField(default=True)
    notes = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'medication_schedules'
        indexes = [
            models.Index(fields=['user']),
            models.Index(fields=['medicine']),
            models.Index(fields=['is_active']),
        ]
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.medicine.name} - {self.dosage} ({self.frequency_per_day}x/day)"


class ReminderHistory(models.Model):
    """Reminder history model."""
    STATUS_CHOICES = [
        ('taken', 'Taken'),
        ('missed', 'Missed'),
        ('skipped', 'Skipped'),
    ]
    
    schedule = models.ForeignKey(
        MedicationSchedule, 
        on_delete=models.CASCADE, 
        related_name='reminder_history'
    )
    scheduled_time = models.DateTimeField()
    status = models.CharField(max_length=20, choices=STATUS_CHOICES)
    taken_at = models.DateTimeField(null=True, blank=True)
    notes = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'reminder_history'
        indexes = [
            models.Index(fields=['schedule']),
            models.Index(fields=['scheduled_time']),
            models.Index(fields=['status']),
        ]
        ordering = ['-scheduled_time']
    
    def __str__(self):
        return f"{self.schedule.medicine.name} - {self.status} at {self.scheduled_time}"


class MedicineIdentificationLog(models.Model):
    """Log of medicine identification attempts."""
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='identification_logs')
    image_path = models.CharField(max_length=500)  # Temporary storage path
    ocr_raw_text = models.TextField()
    detected_name = models.CharField(max_length=200, blank=True, null=True)
    detected_strength = models.CharField(max_length=50, blank=True, null=True)
    detected_form = models.CharField(max_length=20, blank=True, null=True)
    confidence_score = models.IntegerField(
        validators=[MinValueValidator(0), MaxValueValidator(100)]
    )
    user_confirmed = models.BooleanField(default=False)
    user_corrected_name = models.CharField(max_length=200, blank=True, null=True)
    user_corrected_strength = models.CharField(max_length=50, blank=True, null=True)
    user_corrected_form = models.CharField(max_length=20, blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'medicine_identification_logs'
        indexes = [
            models.Index(fields=['user']),
            models.Index(fields=['confidence_score']),
            models.Index(fields=['user_confirmed']),
        ]
        ordering = ['-created_at']
    
    def __str__(self):
        return f"ID {self.id} - {self.detected_name or 'Unknown'} (Confidence: {self.confidence_score}%)"

