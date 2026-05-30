# Openness Government

A professional Flutter application that connects government and people through transparency and engagement.

## Overview

**Openness Government** is a modern platform designed to bridge the communication gap between government institutions and citizens. The application allows:

- **Government**: To showcase achievements, projects, and progress transparently
- **People**: To submit requests, voice concerns, and support community initiatives
- **Community**: To engage through comments, support systems, and collaborative problem-solving

## Features

### 🏛️ Government Achievements
- Display government accomplishments with images and detailed descriptions
- Categorize achievements (Infrastructure, Education, Healthcare, etc.)
- Timeline view of progress and milestones

### 💬 People's Requests
- Citizens can submit requests with descriptions and supporting images
- Category-based organization
- Location tagging for relevant issues
- Status tracking (Pending, In Progress, Completed, Rejected)
- Community support system (upvoting)
- Comment system for discussions

### 👤 User Profiles
- Email/password authentication
- Profile management
- View personal requests and activity

### 🌐 Multilingual Support
- Full support for English and Khmer (ខ្មែរ)
- Easy language switching
- Localized content throughout the app

### 🎨 Modern UI/UX
- Clean, professional design
- Dark mode support
- Responsive layout
- Material Design 3
- Smooth animations

## Technology Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **Backend**: Firebase (Authentication, Firestore, Storage)
- **State Management**: Provider
- **Internationalization**: Flutter Intl

## Setup Instructions

### Prerequisites
1. Flutter SDK (3.x or higher)
2. Dart SDK
3. Firebase account

### Installation

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure Firebase**
   ```bash
   flutterfire configure
   ```

3. **Generate localization files**
   ```bash
   flutter gen-l10n
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart
├── models/          # Data models
├── providers/       # State management
├── screens/         # UI screens
├── services/        # Business logic
├── theme/           # App theming
└── widgets/         # Reusable widgets
```

## License

Built for transparent governance and citizen participation.

