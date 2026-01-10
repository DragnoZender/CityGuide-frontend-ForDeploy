# 📱 CityGuide Flutter Frontend

A comprehensive cross-platform mobile application for exploring and managing places across Indian cities with JWT authentication, admin panel, and Google Maps-style reviews.

![Flutter](https://img.shields.io/badge/flutter-3.38.5-blue)
![Dart](https://img.shields.io/badge/dart-3.10+-blue)
![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android%20%7C%20Web-lightgrey)
![Status](https://img.shields.io/badge/status-production%20ready-brightgreen)

---

## 📋 Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the App](#running-the-app)
- [Project Structure](#project-structure)
- [User Features](#user-features)
- [Admin Features](#admin-features)
- [State Management](#state-management)
- [API Integration](#api-integration)
- [UI Components](#ui-components)
- [Building for Production](#building-for-production)
- [Troubleshooting](#troubleshooting)

---

## ✨ Features

### 🔐 Authentication & Security
- ✅ User registration with validation
- ✅ Secure login with JWT tokens (7-day expiry)
- ✅ Session restoration on app restart
- ✅ Automatic token management
- ✅ Role-based access (User/Admin)
- ✅ Logout functionality

### 🏙️ Core User Features
- ✅ Browse 10 Indian cities dynamically
- ✅ View places by city with horizontal card design
- ✅ Search places by keyword, city, and rating
- ✅ Filter by city and minimum rating
- ✅ Sort by name, rating, or date added
- ✅ Infinite scroll pagination (10 items per page)
- ✅ View detailed place information
- ✅ Google Maps-style rating and review system
- ✅ Add/remove favorites with filtering and sorting
- ✅ User profile with liked places

### 📝 Place Management
- ✅ Submit new places for admin approval
- ✅ Track submission status (pending/approved/rejected)
- ✅ Edit own places (requires admin approval)
- ✅ Track update requests
- ✅ Delete own places
- ✅ View "My Properties" with reviews
- ✅ Reply to reviews as place owner
- ✅ Upload images or use URLs
- ✅ Add contact info (address, phone, website)

### ⭐ Reviews & Ratings
- ✅ Google Maps-style rating display
- ✅ 5-star rating system with distribution bars
- ✅ Write reviews with star selection and comments
- ✅ View all reviews with user info and timestamps
- ✅ Owner replies to reviews
- ✅ Duplicate review prevention (one per user per place)
- ✅ Instant rating updates
- ✅ Average rating calculation

### 🔗 External Integrations
- ✅ Google Maps integration (tap address to open)
- ✅ Phone dialer integration (tap to call)
- ✅ Website launcher (tap to visit)
- ✅ Image upload from device
- ✅ Image URL support

### 👑 Admin Features
- ✅ Comprehensive admin dashboard with statistics
- ✅ User management (ban/unban, delete users)
- ✅ Place management (view all, delete any place)
- ✅ Submission approval system
- ✅ Update request approval system
- ✅ Places breakdown by category and city
- ✅ Real-time statistics

### 🎨 UI/UX Excellence
- ✅ Modern Material 3 design
- ✅ Animated splash screen with fade/scale effects
- ✅ Beautiful gradient themes
- ✅ Category-specific colors (15 categories)
- ✅ Smooth page transitions
- ✅ Animated favorite button
- ✅ Loading states with spinners
- ✅ Error handling with user-friendly messages
- ✅ Rich notifications and snackbars
- ✅ Swipe-to-delete with confirmation
- ✅ Pull-to-refresh functionality
- ✅ Empty state messages
- ✅ Image loading with fallbacks

---

## 🛠️ Tech Stack

### Framework & Language
- **Framework**: Flutter 3.38.5
- **Language**: Dart 3.10+
- **Platform Support**: iOS, Android, Web, Windows

### State Management
- **Provider**: ^6.1.1 - Authentication and places state management

### Networking & Storage
- **Dio**: ^5.3.2 - HTTP client with interceptors
- **SharedPreferences**: ^2.2.2 - Local token storage

### UI & Media
- **Flutter SpinKit**: ^5.2.0 - Loading indicators
- **URL Launcher**: ^6.2.2 - Maps, phone, website integration
- **Image Picker**: ^1.0.7 - Device image selection
- **Image Picker Web**: ^3.1.1 - Web image support

### Design System
- **Material 3**: Modern design language
- **Custom Gradients**: Beautiful color schemes
- **Category Icons**: 15 unique category designs

---
## 📦 Installation

### Prerequisites

- **Flutter SDK**: 3.0 or higher
- **Dart SDK**: 3.10 or higher
- **Android Studio** (for Android development)
- **Xcode** (for iOS development - macOS only)
- **Chrome** (for web development)
- **Visual Studio** (for Windows development)

### Step 1: Verify Flutter Installation

```bash
flutter doctor
```

**Expected Output**:
```
[✓] Flutter (Channel stable, 3.38.5)
[✓] Android toolchain - develop for Android devices
[✓] Chrome - develop for the web
[✓] Android Studio
[✓] Connected device
```

### Step 2: Clone and Navigate

```bash
cd city_guide/frontend
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

**Expected Output**:
```
Running "flutter pub get" in frontend...
Resolving dependencies...
+ dio 5.3.2
+ provider 6.1.1
+ shared_preferences 2.2.2
+ flutter_spinkit 5.2.0
+ url_launcher 6.2.2
+ image_picker 1.0.7
+ image_picker_web 3.1.1
Got dependencies!
```

### Step 4: Verify Installation

```bash
flutter pub outdated
```

---

## 🔧 Configuration

### API URL Configuration

The app automatically detects the environment (web/mobile) and uses the appropriate API URL.

**Edit**: `lib/services/api_service.dart`

```dart
class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      // Web environment - use localhost
      return 'http://localhost:8080/api';
    } else {
      // Mobile environment - use your computer's IP address
      return 'http://YOUR_IP_ADDRESS:8080/api';
    }
  }
}
```

### Find Your IP Address

**Windows**:
```bash
ipconfig | findstr IPv4
# Output: IPv4 Address. . . . . . . . . . . : 192.168.1.100
```

**Linux/Mac**:
```bash
ifconfig | grep "inet "
# Output: inet 192.168.1.100 netmask 0xffffff00
```

### Update for Mobile Testing

Replace `YOUR_IP_ADDRESS` with your actual IP:

```dart
return 'http://192.168.1.100:8080/api';
```

### Network Requirements

✅ Backend server must be running on port 8080
✅ Mobile device and server on same WiFi network
✅ Windows Firewall allows port 8080

**Configure Firewall** (Windows):
```bash
netsh advfirewall firewall add rule name="CityGuide API" dir=in action=allow protocol=TCP localport=8080
```

---
## 🚀 Running the App

### Run on Web (Chrome)

```bash
flutter run -d chrome
```

**Expected Output**:
```
Launching lib\main.dart on Chrome in debug mode...
Building application for the web...
Waiting for connection from debug service on Chrome...
✓ Built build\web\main.dart.js
```

### Run on Android Device

```bash
# List available devices
flutter devices

# Run on connected device
flutter run
```

**Expected Output**:
```
Connected devices:
RMX3360 (mobile) • ABCD1234 • android-arm64 • Android 12

Launching lib\main.dart on RMX3360 in debug mode...
Running Gradle task 'assembleDebug'...
✓ Built build\app\outputs\flutter-apk\app-debug.apk.
```

### Run on iOS Simulator (macOS only)

```bash
# Open iOS simulator
open -a Simulator

# Run app
flutter run
```

### Run on Windows

```bash
flutter run -d windows
```

### Hot Reload & Restart

While app is running:
- Press **`r`** for hot reload (fast, preserves state)
- Press **`R`** for hot restart (full restart)
- Press **`q`** to quit

---

## 📁 Project Structure

```
frontend/
├── lib/
│   ├── main.dart                                    # App entry point with theme
│   │
│   ├── providers/
│   │   ├── auth_provider.dart                       # Authentication state
│   │   └── places_provider.dart                     # Places state
│   │
│   ├── services/
│   │   └── api_service.dart                         # API client & token management
│   │
│   ├── screens/
│   │   ├── splash_screen.dart                       # Animated splash with session restore
│   │   │
│   │   ├── auth/
│   │   │   ├── login_screen.dart                    # Login UI
│   │   │   └── register_screen.dart                 # Registration UI
│   │   │
│   │   ├── cities_screen.dart                       # Home - Cities list with search
│   │   ├── places_screen.dart                       # Places by city
│   │   ├── place_detail_screen.dart                 # Place details with reviews
│   │   ├── search_screen.dart                       # Search results
│   │   │
│   │   ├── profile_screen.dart                      # User profile with favorites
│   │   ├── favorites_screen.dart                    # Favorites (deprecated)
│   │   │
│   │   ├── add_place_screen.dart                    # Submit new place
│   │   ├── edit_place_screen.dart                   # Edit place (creates update request)
│   │   ├── my_places_screen.dart                    # User's approved places
│   │   ├── my_submissions_screen.dart               # Track submissions
│   │   ├── my_update_requests_screen.dart           # Track update requests
│   │   ├── place_reviews_screen.dart                # All reviews for a place
│   │   │
│   │   └── admin/
│   │       ├── admin_dashboard_screen.dart          # Admin statistics
│   │       ├── admin_users_screen.dart              # User management
│   │       ├── admin_places_screen.dart             # Place management
│   │       ├── admin_submissions_screen.dart        # Approve/reject submissions
│   │       └── admin_update_requests_screen.dart    # Approve/reject updates
│   │
│   ├── models/
│   │   ├── user.dart                                # User model
│   │   ├── place.dart                               # Place model with reviews
│   │   ├── place_submission.dart                    # Submission model
│   │   └── place_update.dart                        # Update request model
│   │
│   └── widgets/
│       └── place_card.dart                          # Reusable place card
│
├── android/                                         # Android configuration
│   └── app/src/main/AndroidManifest.xml            # URL launcher permissions
│
├── ios/                                             # iOS configuration
├── web/                                             # Web configuration
├── windows/                                         # Windows configuration
│
├── pubspec.yaml                                     # Dependencies
└── README.md                                        # This file
```

---
