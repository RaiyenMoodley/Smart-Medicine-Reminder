# Smart Medicine Reminder

A mobile application that uses OCR and AI to identify medicines from photos, with mandatory user confirmation before setting reminders. Built with safety, usability, and reliability as core principles.

## 🏗️ Architecture

The application consists of:

- **Backend**: Django REST Framework API
- **Frontend**: Flutter mobile app
- **Database**: SQLite (development) / PostgreSQL (production)
- **OCR**: Tesseract OCR for text extraction

See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed system architecture.

## 📋 Features

### Core Features
- ✅ User authentication (register/login)
- ✅ Photo-based medicine identification using OCR
- ✅ Manual medicine entry option
- ✅ Mandatory user confirmation for all detected data
- ✅ Medication schedule creation
- ✅ Local push notifications for reminders
- ✅ Medical disclaimer (required before use)
- ✅ Safety features (frequency limits, no auto-dosage)

### Safety Features
- ⚠️ **No automatic dosage assignment** - All dosages must be manually confirmed
- ⚠️ **Medical disclaimer** - Required acceptance before first use
- ⚠️ **Frequency limits** - Maximum 10 reminders per day
- ⚠️ **Confidence scoring** - Low confidence prompts user review
- ⚠️ **Audit logging** - All confirmations and edits are logged

## 🚀 Getting Started

### Prerequisites

- Python 3.9+
- Django 4.2+
- Flutter 3.0+
- Tesseract OCR
- PostgreSQL (for production)

### Backend Setup

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Create virtual environment:**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Install Tesseract OCR:**
   - **macOS**: `brew install tesseract`
   - **Ubuntu**: `sudo apt-get install tesseract-ocr`
   - **Windows**: Download from [GitHub](https://github.com/UB-Mannheim/tesseract/wiki)

5. **Configure environment:**
   ```bash
   cp .env.example .env
   # Edit .env with your settings
   ```

6. **Run migrations:**
   ```bash
   python manage.py migrate
   ```

7. **Create superuser (optional):**
   ```bash
   python manage.py createsuperuser
   ```

8. **Run development server:**
   ```bash
   python manage.py runserver
   ```

The API will be available at `http://localhost:8000/api/v1/`

API documentation: `http://localhost:8000/api/v1/docs/`

### Mobile App Setup

1. **Navigate to mobile directory:**
   ```bash
   cd mobile
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Update API base URL:**
   Edit `lib/utils/api_client.dart` and update the `baseUrl`:
   ```dart
   static const String baseUrl = 'http://YOUR_IP:8000/api/v1';
   ```
   For Android emulator, use `http://10.0.2.2:8000/api/v1`
   For iOS simulator, use `http://localhost:8000/api/v1`

4. **Run the app:**
   ```bash
   flutter run
   ```

## 📱 User Flow

1. **Registration/Login**: User creates account or logs in
2. **Disclaimer**: User must accept medical disclaimer
3. **Add Medicine**: 
   - User taps "Add Medicine"
   - Takes photo of medicine box/bottle
   - OCR extracts text and identifies medicine
   - App displays detected info with confidence score
   - **User must confirm or correct** the information
4. **Create Schedule**:
   - User sets dosage (e.g., "1 tablet")
   - User sets frequency (e.g., twice daily)
   - User sets specific reminder times
   - Schedule is saved and notifications are scheduled
5. **Reminders**: Local notifications are sent at scheduled times

## 🔒 Safety & Compliance

### Medical Disclaimer
The app displays a comprehensive medical disclaimer that users must accept before use. Key points:
- App is for informational purposes only
- Does not provide medical advice
- All information must be verified by user
- No drug interaction checking
- Consult healthcare provider for medical decisions

### Data Safety
- All detected medicine data requires user confirmation
- No automatic dosage assignment
- Frequency limits prevent unsafe reminder frequencies
- All user actions are logged for audit purposes

## 📊 Database Schema

See [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) for detailed schema documentation.

Key models:
- **User**: User accounts and authentication
- **Medicine**: Medicine information
- **MedicationSchedule**: Reminder schedules
- **ReminderHistory**: Log of reminder actions
- **MedicineIdentificationLog**: OCR identification logs

## 🔌 API Endpoints

See [API_ENDPOINTS.md](API_ENDPOINTS.md) for complete API documentation.

### Key Endpoints

**Authentication:**
- `POST /api/v1/auth/register/` - Register new user
- `POST /api/v1/auth/login/` - Login
- `POST /api/v1/auth/accept-disclaimer/` - Accept disclaimer

**Medicine:**
- `POST /api/v1/medicine/identify/` - Identify medicine from image
- `POST /api/v1/medicine/confirm/` - Confirm medicine identification
- `GET /api/v1/medicine/` - List user's medicines
- `GET /api/v1/medicine/{id}/` - Get medicine details

**Schedules:**
- `POST /api/v1/schedules/` - Create schedule
- `GET /api/v1/schedules/` - List schedules
- `PATCH /api/v1/schedules/{id}/` - Update schedule
- `DELETE /api/v1/schedules/{id}/` - Delete schedule

## 🧪 Testing

### Backend Tests
```bash
cd backend
python manage.py test
```

### Mobile Tests
```bash
cd mobile
flutter test
```

## 📦 Deployment

### Backend Deployment

1. Set `DEBUG=False` in production settings
2. Configure PostgreSQL database
3. Set up environment variables
4. Run migrations
5. Collect static files: `python manage.py collectstatic`
6. Use a production WSGI server (e.g., Gunicorn)

### Mobile Deployment

1. Update API base URL to production endpoint
2. Build release APK/IPA:
   ```bash
   flutter build apk --release  # Android
   flutter build ios --release   # iOS
   ```

## 🔧 Configuration

### Backend Configuration

Edit `backend/medicinereminder/settings.py` or use environment variables:
- `SECRET_KEY`: Django secret key
- `DEBUG`: Debug mode (False in production)
- `ALLOWED_HOSTS`: Allowed hostnames
- `TESSERACT_CMD`: Path to Tesseract executable

### Mobile Configuration

Edit `mobile/lib/utils/api_client.dart`:
- `baseUrl`: API base URL

## 📝 Development Notes

### OCR Processing
- Uses Tesseract OCR for text extraction
- Parses medicine name, strength, and form from extracted text
- Calculates confidence score based on extracted information
- Low confidence (<70%) prompts user to review

### Notifications
- Uses `flutter_local_notifications` for local notifications
- Notifications are scheduled when schedules are created/updated
- Notifications are cancelled when schedules are deleted/deactivated

### Safety Measures
- Maximum 10 reminders per day per schedule
- All detected data requires user confirmation
- No automatic dosage suggestions
- All user edits are logged

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## ⚠️ Important Notes

- **This app does not provide medical advice**
- **Always consult healthcare providers for medication decisions**
- **Verify all detected medicine information**
- **Do not rely solely on this app for medication management**

## 🐛 Troubleshooting

### OCR Not Working
- Ensure Tesseract is installed and in PATH
- Check `TESSERACT_CMD` setting
- Verify image quality and format

### Notifications Not Showing
- Check device notification permissions
- Verify notification service initialization
- Check schedule times are in the future

### API Connection Issues
- Verify backend server is running
- Check API base URL in mobile app
- Ensure CORS is configured correctly

## 📚 Additional Resources

- [Django Documentation](https://docs.djangoproject.com/)
- [Flutter Documentation](https://flutter.dev/docs)
- [Tesseract OCR](https://github.com/tesseract-ocr/tesseract)
- [Django REST Framework](https://www.django-rest-framework.org/)
