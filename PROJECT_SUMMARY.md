# Smart Medicine Reminder - Project Summary

## Overview

A comprehensive mobile application that uses OCR and AI to identify medicines from photos, with mandatory user confirmation before setting reminders. The project prioritizes safety, usability, and reliability.

## Project Structure

```
Smart-Medicine-Reminder/
├── backend/                 # Django REST Framework API
│   ├── api/                # Main API app
│   │   ├── models.py       # Database models
│   │   ├── serializers.py  # API serializers
│   │   ├── views/          # API views
│   │   ├── urls/           # URL routing
│   │   └── services/       # OCR and parsing services
│   ├── medicinereminder/   # Django project settings
│   └── requirements.txt     # Python dependencies
│
├── mobile/                  # Flutter mobile app
│   ├── lib/
│   │   ├── models/         # Data models
│   │   ├── providers/      # State management
│   │   ├── screens/        # UI screens
│   │   └── utils/          # Utilities (API, OCR, notifications)
│   └── pubspec.yaml        # Flutter dependencies
│
└── Documentation/
    ├── ARCHITECTURE.md     # System architecture
    ├── DATABASE_SCHEMA.md  # Database design
    ├── API_ENDPOINTS.md    # API documentation
    ├── SETUP_GUIDE.md      # Setup instructions
    └── README.md           # Main documentation
```

## Key Components

### Backend (Django)

**Models:**
- `User`: Custom user model with disclaimer acceptance tracking
- `Medicine`: Medicine information (name, strength, form)
- `MedicationSchedule`: Reminder schedules with times and frequency
- `ReminderHistory`: Log of reminder actions
- `MedicineIdentificationLog`: OCR identification audit trail

**Services:**
- `OCRService`: Text extraction using Tesseract OCR
- `MedicineParser`: Medicine data parsing and validation

**API Endpoints:**
- Authentication (register, login, disclaimer)
- Medicine identification and management
- Schedule creation and management
- Reminder history logging

### Mobile App (Flutter)

**Screens:**
- Authentication (Login, Register)
- Disclaimer acceptance
- Home/Dashboard
- Medicine management (Add, List, Confirm)
- Schedule creation and management

**Providers (State Management):**
- `AuthProvider`: Authentication state
- `MedicineProvider`: Medicine data management
- `ScheduleProvider`: Schedule and notification management

**Services:**
- `ApiClient`: HTTP client for backend communication
- `OCRService`: Client-side OCR (optional, mainly backend)
- `NotificationService`: Local notification scheduling

## Core Features Implemented

✅ **User Authentication**
- Registration with email/password
- JWT-based authentication
- Session management

✅ **Medicine Identification**
- Photo capture (camera/gallery)
- OCR text extraction
- Medicine parsing (name, strength, form)
- Confidence scoring
- **Mandatory user confirmation**

✅ **Medicine Management**
- List medicines
- Manual entry option
- Edit/delete medicines

✅ **Schedule Management**
- Create schedules with dosage and frequency
- Set reminder times
- Activate/deactivate schedules
- View schedule list

✅ **Notifications**
- Local push notifications
- Scheduled reminders
- Notification management

✅ **Safety Features**
- Medical disclaimer (required)
- No automatic dosage assignment
- Frequency limits (max 10/day)
- Confidence scoring
- Audit logging

## Technology Stack

### Backend
- **Framework**: Django 4.2 + Django REST Framework
- **Database**: SQLite (dev) / PostgreSQL (prod)
- **OCR**: Tesseract OCR (pytesseract)
- **Authentication**: JWT (djangorestframework-simplejwt)
- **Image Processing**: Pillow

### Frontend
- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **HTTP**: Dio
- **Local Storage**: SharedPreferences, Hive
- **Camera**: camera package
- **OCR**: google_mlkit_text_recognition
- **Notifications**: flutter_local_notifications

## Safety & Compliance

### Medical Disclaimer
- Comprehensive disclaimer displayed on first use
- Required acceptance before app usage
- Clear warnings about limitations

### Data Safety
- All OCR results require user confirmation
- No automatic dosage suggestions
- Frequency limits prevent unsafe schedules
- All user actions logged for audit

### User Control
- Users can correct all detected information
- Manual entry option available
- Full control over schedules and reminders

## User Flow

1. **Registration/Login** → User creates account or logs in
2. **Disclaimer** → User must accept medical disclaimer
3. **Add Medicine**:
   - Take photo or select from gallery
   - OCR processes image
   - App displays detected info with confidence
   - **User confirms or corrects** information
4. **Create Schedule**:
   - Set dosage (e.g., "1 tablet")
   - Set frequency (1-4 times per day)
   - Set specific reminder times
   - Save schedule
5. **Notifications** → Local notifications sent at scheduled times

## API Design

### Authentication
- `POST /auth/register/` - Register
- `POST /auth/login/` - Login
- `POST /auth/accept-disclaimer/` - Accept disclaimer

### Medicine
- `POST /medicine/identify/` - Identify from image
- `POST /medicine/confirm/` - Confirm identification
- `GET /medicine/` - List medicines
- `GET /medicine/{id}/` - Get details
- `PATCH /medicine/{id}/` - Update
- `DELETE /medicine/{id}/` - Delete

### Schedules
- `POST /schedules/` - Create schedule
- `GET /schedules/` - List schedules
- `PATCH /schedules/{id}/` - Update schedule
- `DELETE /schedules/{id}/` - Delete schedule

### Reminders
- `POST /reminders/log/` - Log reminder action
- `GET /reminders/history/` - Get history

## Database Schema

**User**
- Email, password, name, phone
- Disclaimer acceptance timestamp

**Medicine**
- Name, strength, form, manufacturer
- User relationship

**MedicationSchedule**
- Medicine, dosage, frequency
- Reminder times (JSON array)
- Start/end dates, active status

**ReminderHistory**
- Schedule, scheduled time
- Status (taken/missed/skipped)
- Taken timestamp

**MedicineIdentificationLog**
- OCR raw text
- Detected information
- Confidence score
- User corrections
- Confirmation status

## Security Features

- JWT authentication with refresh tokens
- Password hashing (Django default)
- HTTPS for production
- Input validation on all endpoints
- Rate limiting (recommended for production)
- CORS configuration

## Development Status

✅ **Completed:**
- Backend API with all endpoints
- OCR service and medicine parsing
- Flutter app with all screens
- Authentication flow
- Medicine identification flow
- Schedule creation
- Local notifications
- Safety features and disclaimers

🔄 **Future Enhancements:**
- Missed dose tracking
- Refill reminders
- Drug interaction warnings
- Caregiver access
- Medicine database integration (OpenFDA, RxNorm)
- Cloud image storage
- Analytics and reporting

## Testing

### Backend Testing
```bash
cd backend
python manage.py test
```

### Mobile Testing
```bash
cd mobile
flutter test
```

## Deployment

### Backend
- Use PostgreSQL in production
- Set DEBUG=False
- Configure environment variables
- Use Gunicorn + Nginx
- Enable HTTPS

### Mobile
- Update API URL to production
- Build release versions
- Sign and distribute

## Documentation

- **ARCHITECTURE.md**: System architecture and design
- **DATABASE_SCHEMA.md**: Database structure
- **API_ENDPOINTS.md**: Complete API documentation
- **SETUP_GUIDE.md**: Setup instructions
- **README.md**: Main project documentation

## Important Notes

⚠️ **This app does not provide medical advice**
⚠️ **Always consult healthcare providers**
⚠️ **Verify all detected information**
⚠️ **Do not rely solely on this app**

## License

MIT License

## Support

For issues and questions, please refer to the documentation files or create an issue in the repository.

