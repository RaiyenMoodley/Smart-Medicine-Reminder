# Smart Medicine Reminder - System Architecture

## Overview
A mobile application that uses OCR and AI to identify medicines from photos, with mandatory user confirmation before setting reminders. Built with safety, usability, and reliability as core principles.

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Mobile App (Flutter)                      │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │  Camera/OCR  │  │  Medicine    │  │  Reminders   │       │
│  │  Processing  │  │  Management  │  │  & Notifs    │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ HTTPS/REST API
                            │
┌─────────────────────────────────────────────────────────────┐
│              Django REST Framework Backend                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │  Auth API    │  │  Medicine    │  │  Schedule    │       │
│  │  (JWT)       │  │  API         │  │  API         │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│  ┌──────────────┐  ┌──────────────┐                         │
│  │  OCR Service │  │  Medicine    │                         │
│  │  (Tesseract) │  │  Parser      │                         │
│  └──────────────┘  └──────────────┘                         │
└─────────────────────────────────────────────────────────────┘
                            │
                            │
┌─────────────────────────────────────────────────────────────┐
│                    PostgreSQL Database                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │    Users     │  │  Medicines   │  │  Schedules   │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│  ┌──────────────┐  ┌──────────────┐                         │
│  │  Reminders   │  │  Logs        │                         │
│  └──────────────┘  └──────────────┘                         │
└─────────────────────────────────────────────────────────────┘
```

## Technology Stack

### Frontend (Mobile)
- **Framework**: Flutter (Dart)
- **State Management**: Provider or Riverpod
- **HTTP Client**: Dio or http
- **Local Storage**: SharedPreferences, Hive
- **Camera**: camera package
- **OCR**: Google ML Kit Text Recognition
- **Notifications**: flutter_local_notifications
- **Image Processing**: image package

### Backend
- **Framework**: Django 4.x + Django REST Framework
- **Authentication**: JWT (djangorestframework-simplejwt)
- **OCR Engine**: Tesseract OCR (via pytesseract)
- **Image Processing**: Pillow (PIL)
- **API Documentation**: drf-spectacular (OpenAPI/Swagger)
- **CORS**: django-cors-headers

### Database
- **Development**: SQLite
- **Production**: PostgreSQL

### External Services (Optional)
- **Medicine Database**: OpenFDA API, RxNorm API
- **Cloud Storage**: AWS S3 / Google Cloud Storage (for image storage)

## Data Flow

### Medicine Identification Flow
```
1. User takes photo → Camera captures image
2. Image sent to backend → POST /api/medicine/identify/
3. Backend processes:
   - OCR extraction (Tesseract)
   - Text parsing (regex + NLP)
   - Medicine database lookup (optional)
4. Backend returns:
   - Detected medicine name
   - Strength (e.g., 500mg)
   - Form (tablet, capsule, etc.)
   - Confidence score (0-100)
5. Mobile app displays results
6. User confirms or edits
7. User sets dosage and schedule
8. Schedule saved → POST /api/schedules/
9. Local notifications scheduled
```

## Security Considerations

1. **Authentication**: JWT tokens with refresh mechanism
2. **Data Encryption**: HTTPS for all API calls
3. **Image Storage**: Temporary storage, deleted after processing
4. **Input Validation**: Server-side validation for all inputs
5. **Rate Limiting**: Prevent abuse of OCR endpoints
6. **Medical Disclaimer**: Required acceptance before first use

## Safety Features

1. **Mandatory Confirmation**: All detected data requires user confirmation
2. **No Auto-Dosage**: Never suggest or assign dosages automatically
3. **Frequency Limits**: Prevent unsafe reminder frequencies (e.g., >10/day)
4. **Audit Logging**: Log all user confirmations and edits
5. **Medical Disclaimer**: Clear warning about not providing medical advice

## Scalability Considerations

1. **Image Processing**: Queue-based processing for high load
2. **Caching**: Cache OCR results for similar images
3. **CDN**: Serve static assets via CDN
4. **Database Indexing**: Index on user_id, medicine_id, schedule times
5. **Background Tasks**: Celery for async OCR processing

