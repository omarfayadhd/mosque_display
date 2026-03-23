class AppConstants {
  // App Information
  static const String appName = 'Mosque Display';
  static const String appVersion = '1.0.0';
  
  // Prayer Names
  static const List<String> prayerNames = [
    'fajr',
    'dhuhr', 
    'asr',
    'maghrib',
    'isha'
  ];
  
  // Prayer Display Names
  static const Map<String, String> prayerDisplayNames = {
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr', 
    'maghrib': 'Maghrib',
    'isha': 'Isha'
  };
  
  // Calculation Methods
  static const Map<String, String> calculationMethods = {
    'MWL': 'Muslim World League',
    'ISNA': 'Islamic Society of North America',
    'EGYPT': 'Egyptian General Authority of Survey',
    'MAKKAH': 'Umm Al-Qura University, Makkah',
    'KARACHI': 'University of Islamic Sciences, Karachi'
  };
  
  // Default Iqama Offsets (in minutes)
  static const Map<String, int> defaultIqamaOffsets = {
    'fajr': 15,
    'dhuhr': 10,
    'asr': 10,
    'maghrib': 5,
    'isha': 10
  };
  
  // Cache Settings
  static const int prayerTimesCacheDays = 7;
  static const int maxRetryAttempts = 3;
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double largePadding = 32.0;
  static const double borderRadius = 16.0;
  static const double largeBorderRadius = 20.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Hidden Settings
  static const int tapCountForSettings = 5;
  static const Duration tapTimeout = Duration(seconds: 3);
  static const String settingsPin = '1234';
  
  // Background Service
  static const String prayerTimeRecalculationTask = 'prayerTimeRecalculation';
  static const Duration backgroundTaskInterval = Duration(hours: 24);
}
