import 'package:workmanager/workmanager.dart';
import '../database/database.dart';
import '../utils/prayer_calculator.dart';
import '../utils/app_time.dart';
import '../constants/app_constants.dart';

class MidnightScheduler {
  static const String taskName = AppConstants.prayerTimeRecalculationTask;
  
  /// Initialize WorkManager for midnight tasks
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    
    await Workmanager().registerPeriodicTask(
      taskName,
      taskName,
      frequency: AppConstants.backgroundTaskInterval,
      initialDelay: _getDelayUntilMidnight(),
      constraints: Constraints(
      networkType: NetworkType.notRequired,
      ),
    );
  }
  
  /// Calculate delay until next midnight
  static Duration _getDelayUntilMidnight() {
    final now = AppTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 0, 1); // 12:01 AM
    return tomorrow.difference(now);
  }
  
  /// Cancel all scheduled tasks
  static Future<void> cancelAllTasks() async {
    await Workmanager().cancelAll();
  }
  
  /// Cancel specific task
  static Future<void> cancelTask(String taskName) async {
    await Workmanager().cancelByUniqueName(taskName);
  }
}

/// Background callback function
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == MidnightScheduler.taskName) {
      try {
        // Recalculate prayer times
        final db = MosqueDatabase();
        final config = await db.select(db.mosqueConfig).getSingle();
        
      final latestVerification = await db.getLatestTimeVerification();
      
      if (latestVerification != null) {
        await AppTime.initialize(
          timestampMs: latestVerification.lastKnownGoodTime,
          elapsedMs: latestVerification.elapsedRealtimeAtSync,
          db: db,
        );
      } else {
        await AppTime.initialize(
          timestampMs: config.lastKnownTime > 0 ? config.lastKnownTime : DateTime.now().millisecondsSinceEpoch,
          elapsedMs: 0,
          db: db,
        );
      }
        
        await PrayerCalculator.calculateAndCacheWeeklyTimes(
          db: db,
          config: config,
        );
        
        await db.close();
        return true;
      } catch (e) {
        // Log error but don't crash the background task
        return false;
      }
    }
    return false;
  });
}
