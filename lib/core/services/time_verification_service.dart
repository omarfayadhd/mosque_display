import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_clock/system_clock.dart';

import '../database/database.dart';
import '../utils/app_time.dart';

class TimeVerificationService {
  static AppLifecycleState? _previousState;
  
  /// Handles app lifecycle changes and triggers manual resync baseline.
  static Future<void> onLifecycleStateChanged(AppLifecycleState state, MosqueDatabase db) async {
    debugPrint('TimeVerificationService: Lifecycle transition: $_previousState -> $state');
    
    const targetTransition = AppLifecycleState.resumed;
    final isComingBack = _previousState == AppLifecycleState.inactive || 
                         _previousState == AppLifecycleState.paused ||
                         _previousState == AppLifecycleState.hidden;

    if (state == targetTransition && isComingBack) {
      debugPrint('TimeVerificationService: [RECOGNIZED RETURN] Transition from $_previousState to $state');
      await captureManualSnapshot(db);
    } 
    
    _previousState = state;
  }

  /// Captures a snapshot for manual sync baseline.
  static Future<void> captureManualSnapshot(MosqueDatabase db) async {
    final snapshot = await getSystemClockSnapshot();
    await saveRecord(
      db: db,
      timestamp: snapshot['timestamp']!,
      elapsedRealtime: snapshot['elapsedRealtime']!,
      source: 'manual',
      confidence: 100, // Manual is now absolute 100% since no network exists
    );
  }

  /// Triggers a manual sync capture.
  static Future<void> triggerFullSync(MosqueDatabase db) async {
    debugPrint('TimeVerificationService: Triggering Manual Sync Baseline');
    await captureManualSnapshot(db);
  }

  /// Saves a verification record to the database and updates live clock.
  static Future<void> saveRecord({
    required MosqueDatabase db,
    required int timestamp,
    required int elapsedRealtime,
    required String source,
    required int confidence,
  }) async {
    try {
      final currentYear = DateTime.now().year;

      await db.insertTimeVerification(
        TimeVerificationTableCompanion.insert(
          lastKnownGoodTime: timestamp,
          elapsedRealtimeAtSync: elapsedRealtime,
          validRangeMin: currentYear,
          validRangeMax: currentYear + 5,
          syncSource: source,
          syncConfidence: confidence,
        ),
      );
      
      // Update the live application clock
      AppTime.updateSyncPoint(timestamp, elapsedRealtime);
      
      debugPrint('TimeVerificationService: Saved $source sync snapshot and updated AppTime.');
    } catch (e) {
      debugPrint('TimeVerificationService Error: Failed to save $source snapshot: $e');
    }
  }

  /// Captures the exact system wall clock time and the monotonic elapsed real time simultaneously.
  static Future<Map<String, int>> getSystemClockSnapshot() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsedRealtime = SystemClock.elapsedRealtime().inMilliseconds;

    debugPrint('SystemClock Snapshot: now=$now, elapsedRealtime=$elapsedRealtime');
    
    return {
      'timestamp': now,
      'elapsedRealtime': elapsedRealtime,
    };
  }
}

final timeVerificationStreamProvider = StreamProvider<TimeVerificationTableData?>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchLatestTimeVerification();
});

final latestTimeVerificationProvider = Provider<TimeVerificationTableData?>((ref) {
  return ref.watch(timeVerificationStreamProvider).valueOrNull;
});
