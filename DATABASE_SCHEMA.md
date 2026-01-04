# Database Schema

## Entity Relationship Diagram

```
User
├── id (PK)
├── email (unique)
├── password_hash
├── first_name
├── last_name
├── phone_number
├── created_at
├── updated_at
└── disclaimer_accepted_at

Medicine
├── id (PK)
├── user_id (FK → User)
├── name
├── strength (e.g., "500mg")
├── form (tablet, capsule, syrup, etc.)
├── manufacturer (optional)
├── image_url (optional, for reference)
├── created_at
└── updated_at

MedicationSchedule
├── id (PK)
├── user_id (FK → User)
├── medicine_id (FK → Medicine)
├── dosage (e.g., "1 tablet")
├── frequency_per_day (integer)
├── reminder_times (JSON array of times, e.g., ["08:00", "20:00"])
├── start_date
├── end_date (optional)
├── is_active (boolean)
├── notes (optional)
├── created_at
└── updated_at

ReminderHistory
├── id (PK)
├── schedule_id (FK → MedicationSchedule)
├── scheduled_time
├── status (taken, missed, skipped)
├── taken_at (timestamp, nullable)
├── notes (optional)
└── created_at

MedicineIdentificationLog
├── id (PK)
├── user_id (FK → User)
├── image_path (temporary)
├── ocr_raw_text
├── detected_name
├── detected_strength
├── detected_form
├── confidence_score (0-100)
├── user_confirmed (boolean)
├── user_corrected_name (nullable)
├── user_corrected_strength (nullable)
├── user_corrected_form (nullable)
├── created_at
└── updated_at
```

## Model Relationships

- **User** → **Medicine**: One-to-Many (a user can have multiple medicines)
- **User** → **MedicationSchedule**: One-to-Many
- **Medicine** → **MedicationSchedule**: One-to-Many (same medicine can have multiple schedules)
- **MedicationSchedule** → **ReminderHistory**: One-to-Many
- **User** → **MedicineIdentificationLog**: One-to-Many

## Key Constraints

1. **User.email**: Unique, required, validated format
2. **Medicine.name**: Required, max 200 chars
3. **MedicationSchedule.frequency_per_day**: Between 1 and 10 (safety limit)
4. **MedicationSchedule.reminder_times**: JSON array, validated time format (HH:MM)
5. **ReminderHistory.status**: Enum (taken, missed, skipped)
6. **MedicineIdentificationLog.confidence_score**: 0-100 integer

## Indexes

- `User.email` (unique index)
- `Medicine.user_id` (index for user queries)
- `MedicationSchedule.user_id` (index)
- `MedicationSchedule.is_active` (index for active schedules)
- `MedicationSchedule.reminder_times` (GIN index for JSON queries)
- `ReminderHistory.schedule_id` (index)
- `ReminderHistory.scheduled_time` (index for time-based queries)

