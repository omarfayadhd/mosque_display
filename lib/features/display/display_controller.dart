import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import '../../core/database/database.dart';
import '../../core/utils/prayer_calculator.dart';
import '../../core/utils/time_utils.dart';
import '../../core/utils/app_time.dart';
import '../../core/services/boot_receiver.dart';

class DisplayState {
  final String mosqueName;
  final bool use24HourFormat;
  final String language;
  final int lastKnownTime;
  
  final DateTime sunrise;
  
  final DateTime fajrAdhan;
  final DateTime fajrIqama;
  final DateTime dhuhrAdhan;
  final DateTime dhuhrIqama;
  final DateTime asrAdhan;
  final DateTime asrIqama;
  final DateTime maghribAdhan;
  final DateTime maghribIqama;
  final DateTime ishaAdhan;
  final DateTime ishaIqama;
  
  final NextPrayerInfo nextPrayer;
  
  DisplayState({
    required this.mosqueName,
    required this.use24HourFormat,
    required this.language,
    required this.sunrise,
    required this.fajrAdhan,
    required this.fajrIqama,
    required this.dhuhrAdhan,
    required this.dhuhrIqama,
    required this.asrAdhan,
    required this.asrIqama,
    required this.maghribAdhan,
    required this.maghribIqama,
    required this.ishaAdhan,
    required this.ishaIqama,
    required this.nextPrayer,
    this.lastKnownTime = 0,
  });
  
  bool isPrayerPast(String prayerName) {
    final now = AppTime.now();
    switch (prayerName.toLowerCase()) {
      case 'fajr':
        return now.isAfter(fajrAdhan);
      case 'dhuhr':
        return now.isAfter(dhuhrAdhan);
      case 'asr':
        return now.isAfter(asrAdhan);
      case 'maghrib':
        return now.isAfter(maghribAdhan);
      case 'isha':
        return now.isAfter(ishaAdhan);
      default:
        return false;
    }
  }
  
  Duration iqamaDelay(String prayerName) {
    Duration difference;
    switch (prayerName.toLowerCase()) {
      case 'fajr':
        difference = fajrIqama.difference(fajrAdhan);
        break;
      case 'dhuhr':
        difference = dhuhrIqama.difference(dhuhrAdhan);
        break;
      case 'asr':
        difference = asrIqama.difference(asrAdhan);
        break;
      case 'maghrib':
        difference = maghribIqama.difference(maghribAdhan);
        break;
      case 'isha':
        difference = ishaIqama.difference(ishaAdhan);
        break;
      default:
        difference = Duration.zero;
    }
    
    return difference.isNegative ? Duration.zero : difference;
  }
}

class DisplayController extends StateNotifier<AsyncValue<DisplayState>> {
  final MosqueDatabase db;
  Timer? _midnightTimer;
  
  DisplayController(this.db) : super(const AsyncValue.loading()) {
    _initialize();
    _scheduleMidnightUpdate();
  }
  
  Future<void> _initialize() async {
    try {
      debugPrint('DEBUG: STEP 1 - Starting _initialize');
      var config = await db.select(db.mosqueConfig).getSingleOrNull();
      
      if (config == null) {
        debugPrint('DEBUG: STEP 2 - No config found, forcing initialization');
        await BootReceiver.initialize();
        config = await db.select(db.mosqueConfig).getSingleOrNull();
        
        if (config == null) {
          debugPrint('DEBUG: STEP 2.1 - Still no config found after init, waiting for setup');
          state = const AsyncValue.loading();
          return;
        }
      }
      
      debugPrint('DEBUG: STEP 2.5 - Config fetched: ${config.name}');
      
      debugPrint('DEBUG: STEP 3 - Initializing AppTime');
      final latestVerification = await db.getLatestTimeVerification();
      
      if (latestVerification != null) {
        await AppTime.initialize(
          timestampMs: latestVerification.lastKnownGoodTime,
          elapsedMs: latestVerification.elapsedRealtimeAtSync,
          db: db,
        );
      } else {
        // Fallback or first run
        await AppTime.initialize(
          timestampMs: config.lastKnownTime > 0 ? config.lastKnownTime : DateTime.now().millisecondsSinceEpoch,
          elapsedMs: 0,
          db: db,
        );
      }
      debugPrint('DEBUG: STEP 4 - AppTime Initialized. Current Time: ${AppTime.now()}');

      // Enforce KERALA defaults (Method, Location, Timezone)
      // Coordinates for Kochi, Kerala: 9.9312° N, 76.2673° E
      const keralaLat = 9.9312;
      const keralaLong = 76.2673;
      const keralaTimezone = 'Asia/Kolkata';
      
      debugPrint('DEBUG: STEP 5 - Checking KERALA defaults');
      if (config.calculationMethod != 'KERALA' || 
          (config.latitude - keralaLat).abs() > 0.01 || 
          (config.longitude - keralaLong).abs() > 0.01) {
          
        debugPrint('DEBUG: STEP 6 - Enforcing KERALA defaults');
        await db.update(db.mosqueConfig).replace(
          config.copyWith(
            calculationMethod: 'KERALA',
            latitude: keralaLat,
            longitude: keralaLong,
            timezone: keralaTimezone,
            updatedAt: AppTime.now().millisecondsSinceEpoch,
          ),
        );
        config = await db.select(db.mosqueConfig).getSingleOrNull();
        if (config == null) throw Exception('Failed to refetch config after update');
        
        debugPrint('DEBUG: STEP 7 - Config updated and refetched');
        // Clear cache to force recalculation with new settings
        await db.delete(db.prayerTimesCache).go();
        debugPrint('DEBUG: STEP 8 - Cache cleared');
      }

      debugPrint('DEBUG: STEP 9 - Fetching iqama settings');
      final iqamaSettings = await db.select(db.iqamaSettings).get();
      debugPrint('DEBUG: STEP 10 - Iqama settings fetched: ${iqamaSettings.length}');
      
      debugPrint('DEBUG: STEP 11 - Fetching today cache');
      var todayCache = await (db.select(db.prayerTimesCache)
        ..where((tbl) => tbl.isCurrent.equals(true))).getSingleOrNull();
      debugPrint('DEBUG: STEP 12 - Today cache fetched: ${todayCache != null}');

      if (todayCache == null) {
        debugPrint('DEBUG: Cache missing, calculating weekly times...');
        // Cache missing (offline/expired/cleared) - Recalculate immediately
        await PrayerCalculator.calculateAndCacheWeeklyTimes(
          db: db,
          config: config,
        );
        debugPrint('DEBUG: PROGRESS 3 - Weekly Times Calculated');
        // Retry fetch
        todayCache = await (db.select(db.prayerTimesCache)
          ..where((tbl) => tbl.isCurrent.equals(true))).getSingleOrNull();
        debugPrint('DEBUG: PROGRESS 4 - Retry Cache Fetch: ${todayCache != null}');
          
        if (todayCache == null) {
          throw Exception('Failed to generate prayer times cache');
        }
      }
      
      debugPrint('DEBUG: STEP 13 - Starting Parse');
      // Parse prayer times
      final fajrAdhan = _parseTime(todayCache.fajr);
      final sunrise = _parseTime(todayCache.sunrise);
      final dhuhrAdhan = _parseTime(todayCache.dhuhr);
      final asrAdhan = _parseTime(todayCache.asr);
      final maghribAdhan = _parseTime(todayCache.maghrib);
      final ishaAdhan = _parseTime(todayCache.isha);
      debugPrint('DEBUG: STEP 14 - Parse Completed');
      
      debugPrint('DEBUG: Loading Mosque Config');
      debugPrint('DEBUG: Lat: ${config.latitude}, Long: ${config.longitude}');
      debugPrint('DEBUG: Method: ${config.calculationMethod}');
      debugPrint('DEBUG: Timezone: ${config.timezone}');
      debugPrint('DEBUG: Today Cache: ${todayCache?.toJson()}');

      // Calculate Iqama times with defensive checks
      IqamaSetting? _getSetting(String name) {
        try {
          return iqamaSettings.firstWhere((s) => s.prayerName.toLowerCase() == name.toLowerCase());
        } catch (_) {
          debugPrint('WARNING: Missing iqama setting for $name, using defaults');
          return null;
        }
      }

      final fajrSettings = _getSetting('fajr');
      final dhuhrSettings = _getSetting('dhuhr');
      final asrSettings = _getSetting('asr');
      final maghribSettings = _getSetting('maghrib');
      final ishaSettings = _getSetting('isha');
      
      final fajrIqama = PrayerCalculator.calculateIqamaTime(
        adhanTime: fajrAdhan,
        settings: fajrSettings,
      );
      final dhuhrIqama = PrayerCalculator.calculateIqamaTime(
        adhanTime: dhuhrAdhan,
        settings: dhuhrSettings,
      );
      final asrIqama = PrayerCalculator.calculateIqamaTime(
        adhanTime: asrAdhan,
        settings: asrSettings,
      );
      final maghribIqama = PrayerCalculator.calculateIqamaTime(
        adhanTime: maghribAdhan,
        settings: maghribSettings,
      );
      final ishaIqama = PrayerCalculator.calculateIqamaTime(
        adhanTime: ishaAdhan,
        settings: ishaSettings,
      );
      
      debugPrint('DEBUG: Calculated Times: Fajr=$fajrAdhan, Dhuhr=$dhuhrAdhan');
      debugPrint('DEBUG: STEP 15 - Starting getNextPrayer');
      
      // Get next prayer
      final nextPrayer = TimeUtils.getNextPrayer({
        'fajr': fajrAdhan,
        'dhuhr': dhuhrAdhan,
        'asr': asrAdhan,
        'maghrib': maghribAdhan,
        'isha': ishaAdhan,
      });
      debugPrint('DEBUG: STEP 16 - getNextPrayer Completed: $nextPrayer');
      
      debugPrint('DEBUG: STEP 17 - Setting active state');
      
      state = AsyncValue.data(DisplayState(
        mosqueName: config.name,
        use24HourFormat: config.use24HourFormat,
        language: config.language,
        sunrise: sunrise,
        fajrAdhan: fajrAdhan,
        fajrIqama: fajrIqama,
        dhuhrAdhan: dhuhrAdhan,
        dhuhrIqama: dhuhrIqama,
        asrAdhan: asrAdhan,
        asrIqama: asrIqama,
        maghribAdhan: maghribAdhan,
        maghribIqama: maghribIqama,
        ishaAdhan: ishaAdhan,
        ishaIqama: ishaIqama,
        nextPrayer: nextPrayer,
        lastKnownTime: config.lastKnownTime,
      ));
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
  
  DateTime _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    final now = AppTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
  
  void _scheduleMidnightUpdate() {
    final now = AppTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1, 0, 1);
    final delay = midnight.difference(now);
    
    _midnightTimer = Timer(delay, () {
      _initialize(); // Reload data
      _scheduleMidnightUpdate(); // Schedule next midnight
    });
  }
  
  @override
  void dispose() {
    _midnightTimer?.cancel();
    AppTime.dispose();
    super.dispose();
  }
}

final displayControllerProvider = StateNotifierProvider<DisplayController, AsyncValue<DisplayState>>((ref) {
  final db = ref.watch(databaseProvider);
  return DisplayController(db);
});
