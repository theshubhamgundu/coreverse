# SaveUp Flutter - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Prerequisites Check
```bash
# Check Flutter installation
flutter --version

# Check Dart installation
dart --version

# Verify Flutter doctor
flutter doctor
```

### Step 1: Setup Project
```bash
# Navigate to project directory
cd saveup_flutter

# Get dependencies
flutter pub get

# Verify everything is working
flutter doctor -v
```

### Step 2: Run the App

#### On Android Emulator
```bash
# Start Android emulator first, then:
flutter run
```

#### On iOS Simulator (Mac only)
```bash
# Start iOS simulator first, then:
flutter run
```

#### On Physical Device
```bash
# Connect device via USB, enable USB debugging, then:
flutter run
```

#### On Chrome (Web)
```bash
flutter run -d chrome
```

### Step 3: Login
- Use any username and password (demo mode)
- Example: username: `demo`, password: `demo`

### Step 4: Explore Features

#### Try Investment Features
1. Go to **Investments** tab
2. Click **Add** button
3. Fill in investment details
4. View your portfolio dashboard

#### Try Savings Features
1. Go to **Savings** tab
2. Click **Add** button in Pots tab
3. Create a savings pot with custom icon and color
4. Try starting a challenge

#### Try Social Features
1. Go to **Social** tab
2. Create a savings group
3. Create a friend challenge
4. Check the leaderboard

#### Try Analytics (NEW!)
1. Go to **Dashboard** tab
2. Click **Analytics** quick action
3. View your financial health score
4. Check spending breakdown
5. Create budgets

#### Try Gamification (NEW!)
1. Go to **Dashboard** tab
2. Click **Achievements** quick action
3. View your level and XP
4. Complete daily quests
5. Unlock achievements

#### Try Financial Tools (NEW!)
1. Go to **Dashboard** tab
2. Click **Calculators** quick action
3. Use EMI/SIP calculators
4. Track debts
5. Plan your budget

#### Try Security Settings (NEW!)
1. Go to **Profile** tab
2. Click **Privacy & Security**
3. Enable biometric authentication
4. Set up PIN lock
5. Configure 2FA

---

## 🛠️ Development Commands

### Run in Debug Mode
```bash
flutter run
```

### Run in Release Mode
```bash
flutter run --release
```

### Hot Reload
Press `r` in terminal while app is running

### Hot Restart
Press `R` in terminal while app is running

### Build APK
```bash
flutter build apk --release
```

### Build App Bundle
```bash
flutter build appbundle --release
```

### Clean Build
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📱 Testing on Different Devices

### Android
```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device-id>
```

### iOS (Mac only)
```bash
# List available simulators
xcrun simctl list devices

# Run on specific simulator
flutter run -d <simulator-id>
```

---

## 🐛 Troubleshooting

### Issue: Dependencies not found
```bash
flutter clean
flutter pub get
```

### Issue: Build fails
```bash
flutter clean
cd android && ./gradlew clean
cd ..
flutter run
```

### Issue: Hot reload not working
- Press `R` for full restart
- Or stop and restart the app

### Issue: Emulator not detected
```bash
# Check connected devices
flutter devices

# Restart ADB (Android)
adb kill-server
adb start-server
```

---

## 📦 Project Structure Quick Reference

```
lib/
├── main.dart                 # Entry point
├── models/                   # Data models
│   ├── investment.dart      # Investment models
│   ├── savings.dart         # Savings models
│   ├── social.dart          # Social models
│   ├── analytics.dart       # Analytics models (NEW)
│   ├── gamification.dart    # Gamification models (NEW)
│   └── financial_tools.dart # Financial tools models (NEW)
├── providers/                # State management
│   ├── user_data_provider.dart
│   ├── theme_provider.dart
│   └── security_provider.dart (NEW)
├── screens/                  # UI screens
│   ├── auth/                # Login screens
│   ├── home/                # Dashboard
│   ├── investments/         # Investment features
│   ├── savings/             # Savings features
│   ├── social/              # Social features
│   ├── analytics/           # Analytics screens (NEW)
│   ├── gamification/        # Gamification screens (NEW)
│   ├── tools/               # Financial tools (NEW)
│   ├── security/            # Security settings (NEW)
│   └── profile/             # Profile settings
└── widgets/                  # Reusable components
```

---

## 🎨 Customization Quick Tips

### Change App Theme
Edit `lib/main.dart`:
```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: const Color(0xFF6C63FF), // Change this color
  brightness: Brightness.light,
),
```

### Change App Name
Edit `pubspec.yaml`:
```yaml
name: your_app_name
description: Your app description
```

### Add New Icon
1. Add icon to `assets/icons/`
2. Update `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/icons/your_icon.png
```

---

## 💡 Quick Tips

### Tip 1: Use Hot Reload
- Press `r` for hot reload (keeps state)
- Press `R` for hot restart (resets state)

### Tip 2: Debug with DevTools
```bash
flutter run --observatory-port=9200
```
Then open Chrome DevTools

### Tip 3: Check Performance
```bash
flutter run --profile
```

### Tip 4: View Logs
```bash
flutter logs
```

### Tip 5: Format Code
```bash
dart format lib/
```

---

## 📚 Useful Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Material Design 3](https://m3.material.io/)
- [Provider Package](https://pub.dev/packages/provider)

---

## 🆘 Need Help?

### Common Questions

**Q: How do I add a new feature?**
A: Create a new screen in `lib/screens/`, add widgets in `lib/widgets/`, and update the provider in `lib/providers/`.

**Q: How do I persist data?**
A: Data is automatically saved using SharedPreferences through the UserDataProvider.

**Q: How do I change the app icon?**
A: Replace `assets/icons/app_icon.png` and run:
```bash
flutter pub run flutter_launcher_icons:main
```

**Q: How do I add a new dependency?**
A: Add to `pubspec.yaml` under dependencies, then run:
```bash
flutter pub get
```

---

## ✅ Checklist for First Run

- [ ] Flutter SDK installed
- [ ] Android Studio / VS Code installed
- [ ] Emulator/Simulator running
- [ ] Dependencies installed (`flutter pub get`)
- [ ] No errors in `flutter doctor`
- [ ] App running successfully
- [ ] Can login and navigate
- [ ] Can create investments/savings/groups

---

**Happy Coding! 🎉**

If you encounter any issues, check the troubleshooting section or refer to the main README.md.
