// import 'package:workmanager/workmanager.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import '../database/database.dart';
import '../utils/prayer_calculator.dart';
import 'midnight_scheduler.dart';
import 'watchdog_service.dart';
import 'time_verification_service.dart';

class BootReceiver {
  /// Initialize services on app start
  static Future<void> initialize() async {
    try {
      debugPrint('DEBUG: BootReceiver - Starting initialize');
      
      try {
        // Initialize midnight scheduler
        await MidnightScheduler.initialize();
        debugPrint('DEBUG: BootReceiver - MidnightScheduler initialized');
      } catch (e) {
        debugPrint('WARNING: Failed to initialize MidnightScheduler: $e');
      }
      
      try {
        // Start watchdog service
        await WatchdogService.start();
        debugPrint('DEBUG: BootReceiver - WatchdogService started');
      } catch (e) {
        debugPrint('WARNING: Failed to start WatchdogService: $e');
      }
      
      // Ensure default data exists so the display can start immediately
      await _ensureDefaults();
      debugPrint('DEBUG: BootReceiver - _ensureDefaults completed');
      
      // Trigger time verification on boot (NTP + HTTP)
      try {
        final db = MosqueDatabase();
        await TimeVerificationService.triggerFullSync(db);
        await db.close();
        debugPrint('DEBUG: BootReceiver - Boot time sync triggered');
      } catch (e) {
        debugPrint('WARNING: Failed to trigger boot time sync: $e');
      }
      
    } catch (e) {
      debugPrint('CRITICAL: Failed to initialize boot services: $e');
    }
  }
  
  /// Handle app startup
  static Future<void> onAppStart() async {
    await initialize();
  }
  
  /// Handle app resume
  static Future<void> onAppResume() async {
    // Restart watchdog if needed
    if (!WatchdogService.isRunning) {
      await WatchdogService.start();
    }
  }
  
  /// Handle app pause
  static Future<void> onAppPause() async {
    // Don't stop watchdog on pause for kiosk mode
    // WatchdogService.stop();
  }
  
  /// Handle app dispose
  static Future<void> onAppDispose() async {
    // Stop all services
    WatchdogService.stop();
    await MidnightScheduler.cancelAllTasks();
  }

  /// Seed database with sane defaults if first launch (no setup required)
  static Future<void> _ensureDefaults() async {
    final db = MosqueDatabase();
    try {
      final existingConfigs = await db.select(db.mosqueConfig).get();
      if (existingConfigs.isEmpty) {
        debugPrint('DEBUG: Seeding default configuration...');
        // Default location: Kochi, Kerala
        await db.into(db.mosqueConfig).insert(
          MosqueConfigCompanion.insert(
            name: 'Mosque Display',
            latitude: 9.9312,
            longitude: 76.2673,
            calculationMethod: 'KERALA',
            timezone: 'Asia/Kolkata',
            setupCompleted: const Value(true),
            createdAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
        
        // Insert default iqama settings
        final defaultOffsets = [
          {'name': 'fajr', 'offset': 20},
          {'name': 'dhuhr', 'offset': 15},
          {'name': 'asr', 'offset': 15},
          {'name': 'maghrib', 'offset': 5},
          {'name': 'isha', 'offset': 15},
        ];
        for (final item in defaultOffsets) {
          await db.into(db.iqamaSettings).insert(
            IqamaSettingsCompanion.insert(
              prayerName: item['name'] as String,
              offsetMinutes: Value(item['offset'] as int),
            ),
          );
        }
        
        // Initial cache calculation
        final config = await db.select(db.mosqueConfig).getSingle();
        await PrayerCalculator.calculateAndCacheWeeklyTimes(db: db, config: config);
      } else {
        // Enforce KERALA on existing config if not set
        final config = existingConfigs.first;
        if (config.calculationMethod != 'KERALA') {
          await db.update(db.mosqueConfig).replace(
            config.copyWith(
              calculationMethod: 'KERALA',
              latitude: 9.9312,
              longitude: 76.2673,
              timezone: 'Asia/Kolkata',
            ),
          );
        }
      }
    } catch (e, stack) {
      debugPrint('CRITICAL: Database bootstrap failed: $e');
      debugPrint('STACKTRACE: $stack');
      if (e.toString().contains('Null check operator')) {
        debugPrint('DEBUG: Corruption detected, resetting database...');
        // In a real app we might want to delete the file, 
        // but for now let's just try to clear the table
        try {
          await db.delete(db.mosqueConfig).go();
          await db.delete(db.iqamaSettings).go();
          await db.delete(db.prayerTimesCache).go();
          // We don't call _ensureDefaults recursively to avoid infinite loop
        } catch (_) {}
      }
    } finally {
      await db.close();
    }
  }
}
