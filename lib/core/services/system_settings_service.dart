import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';

class SystemSettingsService {
  /// Opens the Android system Date and Time settings.
  /// Falls back to general Time settings and then general Settings if specific ones fail.
  static Future<void> openDateTimeSettings(BuildContext context) async {
    try {
      const intent = AndroidIntent(
        action: 'android.settings.DATE_SETTINGS',
      );
      await intent.launch();
    } catch (e) {
      debugPrint('Failed to open DATE_SETTINGS, trying TIME_SETTINGS: $e');
      try {
        const intent = AndroidIntent(
          action: 'android.settings.TIME_SETTINGS',
        );
        await intent.launch();
      } catch (e2) {
        debugPrint('Failed to open TIME_SETTINGS, trying generic SETTINGS: $e2');
        try {
          const intent = AndroidIntent(
            action: 'android.settings.SETTINGS',
          );
          await intent.launch();
        } catch (e3) {
          debugPrint('All settings intents failed: $e3');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Could not open system settings. Please set date/time manually in TV settings.',
                  style: TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.redAccent,
                duration: Duration(seconds: 5),
              ),
            );
          }
        }
      }
    }
  }
}
