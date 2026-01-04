# Setup Guide

## Quick Start

### 1. Backend Setup (5 minutes)

```bash
# Navigate to backend
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Install Tesseract OCR
# macOS: brew install tesseract
# Ubuntu: sudo apt-get install tesseract-ocr
# Windows: Download from GitHub

# Configure environment
cp .env.example .env
# Edit .env file with your settings

# Run migrations
python manage.py migrate

# Create superuser (optional)
python manage.py createsuperuser

# Run server
python manage.py runserver
```

Backend will run at `http://localhost:8000`

### 2. Mobile App Setup (5 minutes)

```bash
# Navigate to mobile
cd mobile

# Install dependencies
flutter pub get

# Update API URL in lib/utils/api_client.dart
# For Android emulator: http://10.0.2.2:8000/api/v1
# For iOS simulator: http://localhost:8000/api/v1
# For physical device: http://YOUR_COMPUTER_IP:8000/api/v1

# Run app
flutter run
```

## Detailed Setup

### Backend Configuration

1. **Environment Variables** (`.env` file):
   ```
   SECRET_KEY=your-secret-key-here
   DEBUG=True
   ALLOWED_HOSTS=localhost,127.0.0.1
   TESSERACT_CMD=/usr/local/bin/tesseract
   ```

2. **Database**:
   - Development: SQLite (default)
   - Production: PostgreSQL (configure in settings.py)

3. **Tesseract OCR**:
   - Ensure Tesseract is installed
   - Update `TESSERACT_CMD` in settings.py if needed

### Mobile Configuration

1. **API Base URL**:
   - Edit `lib/utils/api_client.dart`
   - Update `baseUrl` constant

2. **Permissions**:
   - Camera permission (for photo capture)
   - Notification permission (for reminders)
   - Storage permission (for image processing)

3. **Platform-specific Setup**:

   **Android** (`android/app/src/main/AndroidManifest.xml`):
   ```xml
   <uses-permission android:name="android.permission.CAMERA"/>
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
   ```

   **iOS** (`ios/Runner/Info.plist`):
   ```xml
   <key>NSCameraUsageDescription</key>
   <string>We need camera access to take photos of medicine</string>
   ```

## Testing the Setup

### Test Backend

1. Visit `http://localhost:8000/api/v1/docs/` - Should see API documentation
2. Test registration:
   ```bash
   curl -X POST http://localhost:8000/api/v1/auth/register/ \
     -H "Content-Type: application/json" \
     -d '{"email":"test@example.com","password":"test123456","password_confirm":"test123456","first_name":"Test","last_name":"User"}'
   ```

### Test Mobile App

1. Launch the app
2. Register a new account
3. Accept the disclaimer
4. Try adding a medicine (photo or manual entry)
5. Create a schedule
6. Verify notifications are scheduled

## Common Issues

### Tesseract Not Found
- **Error**: `TesseractNotFoundError`
- **Solution**: Install Tesseract and update `TESSERACT_CMD` in settings

### API Connection Failed
- **Error**: `Connection refused` or `Network error`
- **Solution**: 
  - Verify backend is running
  - Check API URL in mobile app
  - Ensure firewall allows connections

### Notifications Not Working
- **Error**: Notifications don't appear
- **Solution**:
  - Check notification permissions
  - Verify notification service initialization
  - Check schedule times are in the future

### Image Upload Fails
- **Error**: `400 Bad Request` or file upload error
- **Solution**:
  - Check file size (max 10MB)
  - Verify file format (JPEG, PNG, WebP)
  - Check backend media directory permissions

## Production Deployment

### Backend

1. Set `DEBUG=False`
2. Configure PostgreSQL
3. Set secure `SECRET_KEY`
4. Configure `ALLOWED_HOSTS`
5. Use production WSGI server (Gunicorn)
6. Set up reverse proxy (Nginx)
7. Enable HTTPS

### Mobile

1. Update API URL to production endpoint
2. Build release version:
   ```bash
   flutter build apk --release  # Android
   flutter build ios --release   # iOS
   ```
3. Sign and distribute

## Next Steps

- Review [ARCHITECTURE.md](ARCHITECTURE.md) for system design
- Check [API_ENDPOINTS.md](API_ENDPOINTS.md) for API documentation
- See [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) for database structure

