# API Endpoints Documentation

Base URL: `https://api.medicinereminder.com/api/v1/`

## Authentication

### Register User
```
POST /auth/register/
Request Body:
{
  "email": "user@example.com",
  "password": "securepassword123",
  "first_name": "John",
  "last_name": "Doe",
  "phone_number": "+1234567890"
}

Response (201):
{
  "user": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "John",
    "last_name": "Doe"
  },
  "tokens": {
    "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
    "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
  }
}
```

### Login
```
POST /auth/login/
Request Body:
{
  "email": "user@example.com",
  "password": "securepassword123"
}

Response (200):
{
  "tokens": {
    "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
    "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
  },
  "user": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "disclaimer_accepted_at": "2024-01-15T10:30:00Z"
  }
}
```

### Refresh Token
```
POST /auth/refresh/
Request Body:
{
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}

Response (200):
{
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

### Accept Medical Disclaimer
```
POST /auth/accept-disclaimer/
Headers: Authorization: Bearer <access_token>

Response (200):
{
  "message": "Disclaimer accepted",
  "disclaimer_accepted_at": "2024-01-15T10:30:00Z"
}
```

## Medicine Identification

### Identify Medicine from Image
```
POST /medicine/identify/
Headers: 
  Authorization: Bearer <access_token>
  Content-Type: multipart/form-data

Request Body (form-data):
  image: <file>

Response (200):
{
  "identification_id": 123,
  "detected": {
    "name": "Paracetamol",
    "strength": "500mg",
    "form": "tablet",
    "manufacturer": "Generic Pharma"
  },
  "confidence_score": 85,
  "raw_ocr_text": "PARACETAMOL 500MG TABLETS...",
  "message": "Please review and confirm the detected information"
}
```

### Confirm Medicine Identification
```
POST /medicine/confirm/
Headers: Authorization: Bearer <access_token>

Request Body:
{
  "identification_id": 123,
  "confirmed": true,
  "corrections": {
    "name": "Paracetamol",  // user can correct
    "strength": "500mg",
    "form": "tablet"
  }
}

Response (201):
{
  "medicine": {
    "id": 45,
    "name": "Paracetamol",
    "strength": "500mg",
    "form": "tablet",
    "created_at": "2024-01-15T10:35:00Z"
  },
  "message": "Medicine confirmed and saved"
}
```

## Medicine Management

### List User's Medicines
```
GET /medicine/
Headers: Authorization: Bearer <access_token>

Response (200):
{
  "count": 2,
  "results": [
    {
      "id": 45,
      "name": "Paracetamol",
      "strength": "500mg",
      "form": "tablet",
      "manufacturer": null,
      "created_at": "2024-01-15T10:35:00Z"
    },
    ...
  ]
}
```

### Get Medicine Details
```
GET /medicine/{id}/
Headers: Authorization: Bearer <access_token>

Response (200):
{
  "id": 45,
  "name": "Paracetamol",
  "strength": "500mg",
  "form": "tablet",
  "manufacturer": null,
  "schedules": [
    {
      "id": 12,
      "dosage": "1 tablet",
      "frequency_per_day": 2,
      "reminder_times": ["08:00", "20:00"]
    }
  ],
  "created_at": "2024-01-15T10:35:00Z"
}
```

### Update Medicine
```
PATCH /medicine/{id}/
Headers: Authorization: Bearer <access_token>

Request Body:
{
  "name": "Updated Name",
  "strength": "250mg"
}

Response (200):
{
  "id": 45,
  "name": "Updated Name",
  "strength": "250mg",
  ...
}
```

### Delete Medicine
```
DELETE /medicine/{id}/
Headers: Authorization: Bearer <access_token>

Response (204): No Content
```

## Medication Schedules

### Create Schedule
```
POST /schedules/
Headers: Authorization: Bearer <access_token>

Request Body:
{
  "medicine_id": 45,
  "dosage": "1 tablet",
  "frequency_per_day": 2,
  "reminder_times": ["08:00", "20:00"],
  "start_date": "2024-01-16",
  "end_date": null,
  "notes": "Take with food"
}

Response (201):
{
  "id": 12,
  "medicine": {
    "id": 45,
    "name": "Paracetamol",
    "strength": "500mg"
  },
  "dosage": "1 tablet",
  "frequency_per_day": 2,
  "reminder_times": ["08:00", "20:00"],
  "start_date": "2024-01-16",
  "end_date": null,
  "is_active": true,
  "created_at": "2024-01-15T11:00:00Z"
}
```

### List Schedules
```
GET /schedules/
Headers: Authorization: Bearer <access_token>
Query Params:
  - is_active: true/false (optional)
  - medicine_id: integer (optional)

Response (200):
{
  "count": 3,
  "results": [
    {
      "id": 12,
      "medicine": {...},
      "dosage": "1 tablet",
      "frequency_per_day": 2,
      "reminder_times": ["08:00", "20:00"],
      "is_active": true,
      ...
    },
    ...
  ]
}
```

### Update Schedule
```
PATCH /schedules/{id}/
Headers: Authorization: Bearer <access_token>

Request Body:
{
  "is_active": false,
  "reminder_times": ["09:00", "21:00"]
}

Response (200): { ... }
```

### Delete Schedule
```
DELETE /schedules/{id}/
Headers: Authorization: Bearer <access_token>

Response (204): No Content
```

## Reminder History

### Log Reminder Action
```
POST /reminders/log/
Headers: Authorization: Bearer <access_token>

Request Body:
{
  "schedule_id": 12,
  "scheduled_time": "2024-01-16T08:00:00Z",
  "status": "taken",  // or "missed", "skipped"
  "taken_at": "2024-01-16T08:05:00Z",
  "notes": "Took with breakfast"
}

Response (201):
{
  "id": 456,
  "schedule_id": 12,
  "scheduled_time": "2024-01-16T08:00:00Z",
  "status": "taken",
  "taken_at": "2024-01-16T08:05:00Z",
  "created_at": "2024-01-16T08:05:00Z"
}
```

### Get Reminder History
```
GET /reminders/history/
Headers: Authorization: Bearer <access_token>
Query Params:
  - schedule_id: integer (optional)
  - date_from: YYYY-MM-DD (optional)
  - date_to: YYYY-MM-DD (optional)

Response (200):
{
  "count": 10,
  "results": [
    {
      "id": 456,
      "schedule_id": 12,
      "scheduled_time": "2024-01-16T08:00:00Z",
      "status": "taken",
      "taken_at": "2024-01-16T08:05:00Z",
      ...
    },
    ...
  ]
}
```

## Error Responses

All errors follow this format:
```
{
  "error": "Error code",
  "message": "Human-readable error message",
  "details": {}  // optional additional details
}
```

Common Status Codes:
- 400: Bad Request (validation errors)
- 401: Unauthorized (invalid/missing token)
- 403: Forbidden (insufficient permissions)
- 404: Not Found
- 500: Internal Server Error

