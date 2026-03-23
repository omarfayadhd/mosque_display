import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_clock/system_clock.dart';
import '../database/database.dart';

class AppTime {
  static int _syncTimestampMs = 0;
  static int _syncElapsedMs = 0;
  static Timer? _heartbeatTimer;
  static SharedPreferences? _prefs;
  static MosqueDatabase? _db;

  /// Initialize the time utility with a sync point
  static Future<void> initialize({
    required int timestampMs,
    required int elapsedMs,
    required MosqueDatabase db,
  }) async {
    _db = db;
    _prefs = await SharedPreferences.getInstance();
    
    final currentElapsed = SystemClock.elapsedRealtime().inMilliseconds;
    final lastHeartbeat = _prefs?.getInt('last_known_time') ?? 0;
    
    // Recovery Logic: Use the most recent "safe" time available.
    // We prefer the heartbeat if it's newer than the provided sync record.
    int bestTimestamp = timestampMs;
    if (lastHeartbeat > timestampMs) {
      bestTimestamp = lastHeartbeat;
    }

    // Check if we are resuming after a reboot (current elapsed < stored sync elapsed)
    if (currentElapsed < elapsedMs) {
      // Reboot detected. We start counting from our best timestamp at the reboot moment.
      _syncTimestampMs = bestTimestamp;
      _syncElapsedMs = 0; // Relative to boot
      print('DEBUG: AppTime - Reboot detected. Resuming from $bestTimestamp');
    } else {
      // Normal resume or initialization during same session
      _syncTimestampMs = timestampMs;
      _syncElapsedMs = elapsedMs;
      print('DEBUG: AppTime - Session resume. Using sync point $timestampMs');
    }
    
    _startHeartbeat();
  }

  /// Update the sync point with high-integrity data (NTP, HTTP, or Manual)
  static void updateSyncPoint(int timestampMs, int elapsedMs) {
    _syncTimestampMs = timestampMs;
    _syncElapsedMs = elapsedMs;
    print('DEBUG: AppTime - Sync point updated to $timestampMs at elapsed $elapsedMs');
  }

  /// Get the corrected current time (Monotonic)
  static DateTime now() {
    if (_syncTimestampMs == 0) return DateTime.now();
    
    final currentElapsed = SystemClock.elapsedRealtime().inMilliseconds;
    final delta = currentElapsed - _syncElapsedMs;
    return DateTime.fromMillisecondsSinceEpoch(_syncTimestampMs + delta);
  }

  /// Start periodic background save of current time (EVERY SECOND for RTC tracking)
  static void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _saveHeartbeat();
    });
  }

  static Future<void> _saveHeartbeat() async {
    final currentTime = now().millisecondsSinceEpoch;
    
    // Save to SharedPreferences for high-frequency RTC tracking
    await _prefs?.setInt('last_known_time', currentTime);
    
    // Every 60 seconds (when seconds == 0), also save to DB for permanent storage
    if (DateTime.now().second == 0 && _db != null) {
      try {
        final config = await _db!.select(_db!.mosqueConfig).getSingle();
        await _db!.update(_db!.mosqueConfig).replace(
          config.copyWith(
            lastKnownTime: currentTime,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      } catch (e) {
        print('DEBUG: AppTime - Failed to save time heartbeat: $e');
      }
    }
  }

  static void dispose() {
    _heartbeatTimer?.cancel();
  }
}
