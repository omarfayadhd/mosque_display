import 'package:adhan/adhan.dart';
import 'package:drift/drift.dart';
import '../database/database.dart';
import '../constants/prayer_methods.dart';
import 'app_time.dart';

class PrayerCalculator {
  /// Calculate prayer times for a specific date
  static PrayerTimes calculateForDate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required String calculationMethodCode,
    required String timezone,
  }) {
    // Setup coordinates
    final coordinates = Coordinates(latitude, longitude);
    
    // Select calculation method
    final params = PrayerMethods.getCalculationParameters(calculationMethodCode);
    
    // Calculate prayer times
    return PrayerTimes(
      coordinates,
      DateComponents.from(date),
      params,
    );
  }
  
  static Future<void> calculateAndCacheWeeklyTimes({
    required MosqueDatabase db,
    required MosqueConfigData config,
  }) async {
    final today = AppTime.now();
    
    // Clear old cache
    await db.delete(db.prayerTimesCache).go();
    
    for (int i = 0; i < 30; i++) {
      final date = today.add(Duration(days: i));
      final times = calculateForDate(
        date: date,
        latitude: config.latitude,
        longitude: config.longitude,
        calculationMethodCode: config.calculationMethod,
        timezone: config.timezone,
      );
      
      // Store in database
      await db.into(db.prayerTimesCache).insert(
        PrayerTimesCacheCompanion.insert(
          date: _formatDate(date),
          fajr: _formatTime(times.fajr),
          sunrise: _formatTime(times.sunrise),
          dhuhr: _formatTime(times.dhuhr),
          asr: _formatTime(times.asr),
          maghrib: _formatTime(times.maghrib),
          isha: _formatTime(times.isha),
          calculatedAt: AppTime.now().millisecondsSinceEpoch,
          isCurrent: Value(i == 0),
        ),
      );
    }
  }
  
  /// Get Iqama time based on Adhan time and settings
  static DateTime calculateIqamaTime({
    required DateTime adhanTime,
    required dynamic settings,
  }) {
    if (settings == null) {
      // Default fallback if settings are missing
      return adhanTime.add(const Duration(minutes: 10));
    }
    
    if (settings.isFixedTime && settings.fixedTime != null) {
      // Use fixed time
      final parts = settings.fixedTime!.split(':');
      return DateTime(
        adhanTime.year,
        adhanTime.month,
        adhanTime.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    } else {
      // Use offset
      return adhanTime.add(Duration(minutes: settings.offsetMinutes));
    }
  }
  
  /// Get prayer times for today from cache
  static Future<Map<String, DateTime>?> getTodayPrayerTimes(MosqueDatabase db) async {
    try {
      final todayCache = await (db.select(db.prayerTimesCache)
        ..where((tbl) => tbl.isCurrent.equals(true))).getSingle();
      
      final today = AppTime.now();
      
      return {
        'fajr': _parseTime(todayCache.fajr, today),
        'sunrise': _parseTime(todayCache.sunrise, today),
        'dhuhr': _parseTime(todayCache.dhuhr, today),
        'asr': _parseTime(todayCache.asr, today),
        'maghrib': _parseTime(todayCache.maghrib, today),
        'isha': _parseTime(todayCache.isha, today),
      };
    } catch (e) {
      return null;
    }
  }
  
  /// Get Iqama times for today
  static Future<Map<String, DateTime>?> getTodayIqamaTimes(MosqueDatabase db) async {
    try {
      final prayerTimes = await getTodayPrayerTimes(db);
      if (prayerTimes == null) return null;
      
      final iqamaSettings = await db.select(db.iqamaSettings).get();
      final iqamaTimes = <String, DateTime>{};
      
      for (final setting in iqamaSettings) {
        final prayerName = setting.prayerName;
        if (prayerTimes.containsKey(prayerName)) {
          iqamaTimes[prayerName] = calculateIqamaTime(
            adhanTime: prayerTimes[prayerName]!,
            settings: setting,
          );
        }
      }
      
      return iqamaTimes;
    } catch (e) {
      return null;
    }
  }
  
  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
  
  static String _formatTime(DateTime? time) {
    if (time == null) return "00:00";
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
  
  static DateTime _parseTime(String timeStr, DateTime date) {
    final parts = timeStr.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}
