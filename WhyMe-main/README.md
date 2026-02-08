# WhyMe - Truth or Dare

A production-ready Flutter multiplayer party game that randomly selects players using finger-based touch input.

## 🎮 Features

- **Multi-touch finger detection** - Support for unlimited players
- **5 Game modes** - Friends, 18-, Adult (18+), Couples, Family
- **Truth or Dare questions** - 10 questions per category per mode
- **Offline gameplay** - No internet required
- **Cross-platform** - Android, iOS, Web, Desktop
- **Haptic feedback** - Vibration support
- **Local analytics** - Track rounds and mode usage
- **Modern UI** - Beautiful gradient design with animations

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile deployment)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/atulraj13570/WhyMe.git
cd WhyMe
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## 📋 Complete Setup Guide (From Scratch)

### Step 1: Install Flutter SDK
1. Download Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install)
2. Extract to `C:\flutter` (Windows) or `/usr/local/flutter` (Mac/Linux)
3. Add Flutter to PATH:
   - **Windows**: Add `C:\flutter\bin` to System PATH
   - **Mac/Linux**: Add `export PATH="$PATH:/usr/local/flutter/bin"` to `.bashrc`

### Step 2: Verify Installation
```bash
flutter doctor
```
Fix any issues shown by the doctor command.

### Step 3: Clone and Setup Project
```bash
# Clone the repository
git clone https://github.com/atulraj13570/WhyMe.git
cd WhyMe

# Install dependencies
flutter pub get

# Verify everything works
flutter doctor
```

### Step 4: Run the App

#### Option A: Single Device
```bash
# For Edge browser
flutter run -d edge

# For Chrome browser
flutter run -d chrome

# For mobile device (connected via USB)
flutter run
```

#### Option B: Network Access (Mobile + Desktop)
```bash
# Method 1: Use batch script (Windows)
run.bat

# Method 2: Manual commands
# Terminal 1 - Edge browser
flutter run -d edge --web-port=8081

# Terminal 2 - Network server
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0
```

### Step 5: Access URLs
- **Desktop/Edge**: `http://localhost:8081`
- **Mobile/Network**: `http://[YOUR_IP]:8080`
- **Find your IP**: Run `ipconfig` (Windows) or `ifconfig` (Mac/Linux)

### 🔧 Troubleshooting

#### Port Already in Use
```bash
# Kill existing processes
taskkill /f /im dart.exe
taskkill /f /im flutter.exe
```

#### Mobile Can't Connect
1. Check Windows Firewall settings
2. Ensure both devices on same WiFi
3. Use correct IP address (not 127.0.0.1 for mobile)

#### Flutter Doctor Issues
- Install Android Studio for Android development
- Install Xcode for iOS development (Mac only)
- Install Visual Studio for Windows desktop development

## 📱 Supported Platforms

- ✅ Android (API 21+)
- ✅ iOS (12.0+)
- ✅ Web (Chrome, Safari, Firefox)
- ✅ Windows Desktop
- ✅ macOS Desktop
- ✅ Linux Desktop

## 🎯 How to Play

1. **Home Screen**: Place fingers on screen to test multi-touch
2. **Select Mode**: Choose from 5 different game modes
3. **Choose Fate**: Pick Truth or Dare
4. **Answer/Perform**: Complete the challenge
5. **Next Turn**: Continue the fun!

## 🏗️ Architecture

```
lib/
├── data/           # Game questions database
├── models/         # Data models (TouchPoint)
├── painters/       # Custom painters (TouchPainter)
├── screens/        # UI screens
├── utils/          # Utilities (preferences, vibration)
└── main.dart       # App entry point
```

## 🔧 Configuration

### Android
- Package: `com.whyme.truthordare`
- Min SDK: 21
- Target SDK: 34
- Permissions: VIBRATE, INTERNET

### iOS
- Bundle ID: `com.whyme.truthordare`
- Min iOS: 12.0
- Capabilities: Multi-touch

## 📊 Analytics

The app tracks:
- Total rounds played
- Mode usage statistics
- User preferences

All data is stored locally using SharedPreferences.

## 🎨 Customization

### Adding New Questions
Edit `lib/data/questions.dart` to add more truth/dare questions for any mode.

### Changing Colors
Modify the color arrays in `lib/screens/home_screen.dart` for different finger colors.

### UI Themes
Update gradient colors in each screen's Container decoration.

## 🚀 Deployment

### Android (Play Store)
```bash
flutter build appbundle --release
```

### iOS (App Store)
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📞 Support

For support, email support@whyme-app.com or create an issue on GitHub.

## 🎉 Acknowledgments

- Flutter team for the amazing framework
- Contributors and testers
- Party game enthusiasts worldwide!