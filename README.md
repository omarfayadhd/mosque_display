# 🕌 Mosque Prayer Times Display System

A Flutter-based Android TV application that displays Islamic prayer times on vertical displays in mosques. Runs 100% offline after initial setup.

## 🎯 Features

- ✅ Automatic 5 daily prayer time calculations
- ✅ Real-time countdown to next prayer
- ✅ Iqama (congregation) time display
- ✅ Hijri calendar integration
- ✅ 100% offline operation (no internet required)
- ✅ Auto-start on device boot
- ✅ Kiosk mode (prevents exits)
- ✅ Beautiful vertical UI optimized for mosque displays
- ✅ English & Arabic localization
- ✅ Multiple calculation methods (MWL, ISNA, Egyptian, Makkah, Karachi)

## 🏗️ Tech Stack

- **Framework**: Flutter 3.16+
- **Language**: Dart 3.2+
- **Database**: Drift (SQLite)
- **State Management**: Riverpod
- **Prayer Calculations**: Adhan package
- **Platform**: Android TV 7.0+ (API 24+)

## 📋 Prerequisites

- Flutter SDK 3.16 or higher
- Android Studio or VS Code
- Android TV device or emulator
- USB drive (for APK installation)

## 🚀 Installation & Setup

### Step 1: Clone & Build

```bash
# Clone the repository
git clone <repository-url>
cd mosque_display

# Install dependencies
flutter pub get

# Generate database code
flutter pub run build_runner build --delete-conflicting-outputs

# Build APK for Android TV
flutter build apk --release --target-platform android-arm64
```

### Step 2: Install on Android TV

1. **Copy APK to USB Drive**
   - Locate APK: `build/app/outputs/flutter-apk/app-release.apk`
   - Copy to USB drive

2. **Prepare Android TV**
   - Go to Settings → Security & Restrictions
   - Enable "Unknown Sources" for file manager app
   - Set Display → Sleep to "Never"
   - Connect USB drive to TV

3. **Install Application**
   ```
   - Open File Manager on TV
   - Navigate to USB drive
   - Find app-release.apk
   - Click to install
   - Grant required permissions when prompted
   ```

4. **Mount TV in Portrait Mode**
   - Physical rotation: TV should be in vertical/portrait orientation
   - The app will auto-rotate to portrait mode

### Step 3: First-Time Configuration

1. **Launch App**
   - Open "Mosque Display" from TV launcher
   - Welcome screen will appear

2. **Setup Wizard Steps**
   
   **Step 1: Mosque Name**
   - Enter mosque name (e.g., "Al-Noor Mosque")
   - Click Next

   **Step 2: Location Setup**
   - Option A: Auto-detect GPS (requires internet temporarily)
   - Option B: Manual entry (Latitude/Longitude)
   - Option C: City search
   - Click Next

   **Step 3: Calculation Method**
   - Choose from:
     * Muslim World League (Global standard)
     * ISNA (North America)
     * Egyptian Authority (Middle East/Africa)
     * Umm Al-Qura (Saudi Arabia)
     * University of Karachi (South Asia)
   - Recommended method shown based on location
   - Click Next

   **Step 4: Iqama Times**
   - Set congregation time offsets for each prayer:
     * Fajr: +15 minutes (default)
     * Dhuhr: +10 minutes (default)
     * Asr: +10 minutes (default)
     * Maghrib: +5 minutes (default)
     * Isha: +10 minutes (default)
   - Can use fixed times instead of offsets
   - Click Next

   **Step 5: Preferences**
   - Time Format: 12-hour or 24-hour
   - Language: English or Arabic
   - Click Complete Setup

3. **Verification**
   - App will display prayer times immediately
   - Verify today's times are correct
   - Check countdown timer is working

## 🔧 Configuration

### Kiosk Mode Setup

The app automatically enables kiosk mode to prevent users from exiting:

1. **System UI Hidden**: Status bar and navigation bar are hidden
2. **Back Button Disabled**: Hardware back button is disabled
3. **Auto-restart**: App restarts automatically on device boot
4. **Screen Always On**: Display never goes to sleep

### Hidden Admin Settings

Access admin settings by tapping the screen 5 times quickly:

1. **PIN Entry**: Enter 4-digit PIN (default: 1234)
2. **Settings Available**:
   - Mosque information
   - Time format (12/24 hour)
   - Language (English/Arabic)
   - Recalculate prayer times
   - Restart application

### Prayer Time Calculation Methods

Choose the method that best fits your region:

- **Muslim World League (MWL)**: Global standard, used by most Islamic countries
- **ISNA**: Recommended for North America and Canada
- **Egyptian**: Used in Egypt and some African countries
- **Umm Al-Qura**: Official method for Saudi Arabia
- **Karachi**: Used in Pakistan and some South Asian countries

## 📱 Usage

### Main Display

The main display shows:

1. **Mosque Header**: Mosque name with Islamic icons
2. **Date Display**: Gregorian and Hijri dates
3. **Current Time**: Large, prominent time display
4. **Next Prayer Countdown**: Real-time countdown timer
5. **Prayer Times List**: All 5 daily prayers with Adhan and Iqama times

### Visual Indicators

- **Next Prayer**: Highlighted with gold border and glow effect
- **Past Prayers**: Dimmed appearance
- **Current Prayer**: Green color for Iqama times
- **Countdown**: Large, easy-to-read timer

## 🔄 Maintenance

### Daily Operations

The app runs automatically with no manual intervention required:

1. **Midnight Recalculation**: Prayer times are recalculated daily at midnight
2. **Background Services**: WorkManager handles background tasks
3. **Auto-recovery**: App restarts automatically if it crashes
4. **Data Persistence**: All settings and times are stored locally

### Troubleshooting

**App Not Starting**:
- Check if device is in portrait mode
- Verify app has necessary permissions
- Restart the device

**Incorrect Prayer Times**:
- Access admin settings (5 taps)
- Recalculate prayer times
- Check location settings

**Display Issues**:
- Ensure TV is in portrait orientation
- Check display settings (never sleep)
- Restart the application

## 🛠️ Development

### Project Structure

```
lib/
├── main.dart                      # Entry point + Kiosk setup
├── core/
│   ├── constants/                 # App constants and configurations
│   ├── database/                  # Drift database setup and models
│   ├── utils/                     # Utility functions
│   └── services/                  # Background services
├── features/
│   ├── setup/                     # Setup wizard screens
│   ├── display/                   # Main display screens and widgets
│   └── settings/                  # Admin settings screens
└── l10n/                          # Localization files
```

### Key Dependencies

- **riverpod**: State management
- **drift**: Local database
- **adhan**: Prayer time calculations
- **geolocator**: Location services
- **workmanager**: Background tasks
- **wakelock_plus**: Keep screen on
- **google_fonts**: Typography

### Building for Production

```bash
# Clean build
flutter clean
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Build release APK
flutter build apk --release --target-platform android-arm64

# Build for specific architecture
flutter build apk --release --target-platform android-arm
flutter build apk --release --target-platform android-x64
```

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📞 Support

For support and questions:

- Create an issue in the repository
- Check the troubleshooting section
- Review the documentation

## 🔮 Future Enhancements

- [ ] Multiple mosque support
- [ ] Custom themes and colors
- [ ] Prayer notifications
- [ ] Qibla direction indicator
- [ ] Ramadan schedule integration
- [ ] Prayer time adjustments for different seasons
- [ ] Remote configuration via QR code
- [ ] Analytics and usage statistics

---

**Note**: This application is designed specifically for Android TV devices in portrait mode. It may not work correctly on other platforms or orientations.