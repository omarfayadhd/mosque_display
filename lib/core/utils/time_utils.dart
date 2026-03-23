import 'dart:async';
import 'app_time.dart';

class TimeUtils {
  /// Get next prayer information
  static NextPrayerInfo getNextPrayer(Map<String, DateTime> todayPrayers) {
    final now = AppTime.now();
    
    final prayers = [
      {'name': 'Fajr', 'time': todayPrayers['fajr']!},
      {'name': 'Dhuhr', 'time': todayPrayers['dhuhr']!},
      {'name': 'Asr', 'time': todayPrayers['asr']!},
      {'name': 'Maghrib', 'time': todayPrayers['maghrib']!},
      {'name': 'Isha', 'time': todayPrayers['isha']!},
    ];
    
    for (var prayer in prayers) {
      if (now.isBefore(prayer['time'] as DateTime)) {
        return NextPrayerInfo(
          name: prayer['name'] as String,
          time: prayer['time'] as DateTime,
        );
      }
    }
    
    // If past Isha, next prayer is tomorrow's Fajr
    final fajrTime = todayPrayers['fajr'];
    if (fajrTime == null) {
      throw Exception('Critical error: Fajr time missing in todayPrayers map');
    }
    return NextPrayerInfo(
      name: 'Fajr',
      time: fajrTime.add(const Duration(days: 1)),
    );
  }
  
  /// Format countdown duration
  static String formatCountdown(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
  
  /// Create countdown stream
  static Stream<Duration> countdownStream(DateTime targetTime) {
    return Stream.periodic(const Duration(seconds: 1), (_) {
      final now = AppTime.now();
      final difference = targetTime.difference(now);
      return difference.isNegative ? Duration.zero : difference;
    });
  }
  
  /// Format time for display
  static String formatTime(DateTime time, {bool use24Hour = false}) {
    if (use24Hour) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } else {
      final hour = time.hour == 0 ? 12 : (time.hour > 12 ? time.hour - 12 : time.hour);
      final period = time.hour < 12 ? 'AM' : 'PM';
      return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
    }
  }
  
  /// Check if a prayer time has passed
  static bool isPrayerPast(DateTime prayerTime) {
    return AppTime.now().isAfter(prayerTime);
  }
  
  /// Get time until next prayer
  static Duration getTimeUntilNextPrayer(DateTime nextPrayerTime) {
    final now = AppTime.now();
    final difference = nextPrayerTime.difference(now);
    return difference.isNegative ? Duration.zero : difference;
  }
  
  /// Get time until midnight (for daily recalculation)
  static Duration getTimeUntilMidnight() {
    final now = AppTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1, 0, 1);
    return midnight.difference(now);
  }
  
  /// Check if it's currently a prayer time (within 5 minutes)
  static bool isCurrentlyPrayerTime(DateTime prayerTime) {
    final now = AppTime.now();
    final difference = now.difference(prayerTime).abs();
    return difference.inMinutes <= 5;
  }
}

class NextPrayerInfo {
  final String name;
  final DateTime time;
  
  NextPrayerInfo({required this.name, required this.time});
  
  @override
  String toString() {
    return 'NextPrayerInfo(name: $name, time: $time)';
  }
}
