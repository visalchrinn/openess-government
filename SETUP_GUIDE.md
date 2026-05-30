# Openness Government - Setup Guide

## Complete Setup Instructions

### Step 1: Firebase Setup

1. **Create a Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Click "Add project"
   - Enter project name: "Openness Government"
   - Follow the setup wizard

2. **Enable Authentication**
   - In Firebase Console, go to "Authentication"
   - Click "Get Started"
   - Enable "Email/Password" sign-in method

3. **Create Firestore Database**
   - Go to "Firestore Database"
   - Click "Create database"
   - Select "Start in test mode" (we'll update rules later)
   - Choose a location close to your users

4. **Set up Cloud Storage**
   - Go to "Storage"
   - Click "Get started"
   - Use default settings

5. **Configure Firebase for Flutter**
   ```bash
   # Install FlutterFire CLI globally
   dart pub global activate flutterfire_cli
   
   # Run configuration (in project directory)
   cd E:\ABA\Projects\openess
   flutterfire configure
   ```
   
   - Select your Firebase project
   - Choose platforms (Android, iOS, Web)
   - This creates `firebase_options.dart` automatically

### Step 2: Update Firestore Security Rules

In Firebase Console > Firestore Database > Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions
    function isSignedIn() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isSignedIn() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
    
    function isOwner(userId) {
      return isSignedIn() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn() && request.auth.uid == userId;
      allow update: if isOwner(userId) || isAdmin();
      allow delete: if isAdmin();
    }
    
    // Achievements collection
    match /achievements/{achievementId} {
      allow read: if true;  // Public reading
      allow create, update, delete: if isAdmin();
    }
    
    // Requests collection
    match /requests/{requestId} {
      allow read: if true;  // Public reading
      allow create: if isSignedIn();
      allow update: if isOwner(resource.data.userId) || isAdmin();
      allow delete: if isOwner(resource.data.userId) || isAdmin();
    }
    
    // Comments collection
    match /comments/{commentId} {
      allow read: if true;  // Public reading
      allow create: if isSignedIn();
      allow update, delete: if isOwner(resource.data.userId);
    }
  }
}
```

### Step 3: Update Storage Security Rules

In Firebase Console > Storage > Rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Achievements images (admin only)
    match /achievements/{achievementId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && 
                     firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
    
    // Request images (authenticated users)
    match /requests/{requestId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

### Step 4: Create First Admin User

1. Run the app and create an account
2. Go to Firebase Console > Firestore Database
3. Find the `users` collection
4. Click on your user document
5. Click "Add field":
   - Field: `isAdmin`
   - Type: `boolean`
   - Value: `true`
6. Click "Update"

### Step 5: Initial Data Setup (Optional)

You can add sample categories and achievements through Firebase Console or create an admin panel in the app.

**Sample Achievement Structure:**
```json
{
  "title": "New Road Construction",
  "description": "Completed construction of 50km highway...",
  "category": "Infrastructure",
  "imageUrls": ["https://..."],
  "createdAt": "Timestamp",
  "createdBy": "admin-uid",
  "metadata": {}
}
```

**Sample Request Structure:**
```json
{
  "title": "Street Light Repair Request",
  "description": "Street lights not working on Main Street...",
  "category": "Infrastructure",
  "location": "Phnom Penh, Street 123",
  "imageUrls": ["https://..."],
  "status": "pending",
  "userId": "user-uid",
  "userName": "John Doe",
  "createdAt": "Timestamp",
  "supporterIds": [],
  "supportCount": 0
}
```

### Step 6: Run the Application

```bash
# Make sure you're in the project directory
cd E:\ABA\Projects\openess

# Get dependencies
flutter pub get

# Generate localization files
flutter gen-l10n

# Run on web
flutter run -d chrome

# Or run on Android/iOS
flutter run
```

### Step 7: Testing

1. **Test Authentication:**
   - Sign up with a new account
   - Sign in with existing account
   - Sign out

2. **Test Achievements:**
   - View achievements list
   - Open achievement details
   - (As admin) Add new achievements

3. **Test Requests:**
   - View all requests
   - Filter by popular/my requests
   - Create a new request
   - Support/unsupport requests
   - Add comments

4. **Test Language Switching:**
   - Toggle between English and Khmer
   - Verify all text is translated

5. **Test Dark Mode:**
   - Toggle dark mode
   - Verify UI appearance

## Troubleshooting

### Issue: Firebase not initialized
**Solution:** Make sure you ran `flutterfire configure` and `firebase_options.dart` exists.

### Issue: Localization not working
**Solution:** Run `flutter gen-l10n` to generate localization files.

### Issue: Can't upload images
**Solution:** Check Storage security rules and ensure user is authenticated.

### Issue: Can't create admin
**Solution:** Manually add `isAdmin: true` field in Firestore user document.

### Issue: App crashes on startup
**Solution:** 
1. Check Firebase configuration
2. Run `flutter clean`
3. Run `flutter pub get`
4. Restart the app

## Production Deployment

### For Web:
```bash
flutter build web
# Deploy to Firebase Hosting, Vercel, or Netlify
```

### For Android:
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### For iOS:
```bash
flutter build ios --release
```

## Next Steps

1. **Add more features:**
   - Complete request detail screen with comments
   - Image upload for requests
   - Admin panel for managing achievements
   - Push notifications

2. **Optimize:**
   - Add caching
   - Implement pagination
   - Optimize images

3. **Deploy:**
   - Set up CI/CD
   - Deploy to app stores
   - Set up monitoring

## Support

For issues or questions, refer to:
- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- Project README.md

---

**Happy Coding! 🚀**

