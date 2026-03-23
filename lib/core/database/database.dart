import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'database.g.dart';

// Mosque Configuration Table
class MosqueConfig extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get calculationMethod => text()(); // 'MWL', 'ISNA', etc.
  TextColumn get timezone => text()();
  BoolColumn get setupCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get use24HourFormat => boolean().withDefault(const Constant(false))();
  TextColumn get language => text().withDefault(const Constant('en'))(); // 'en' or 'ar'
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get lastKnownTime => integer().withDefault(const Constant(0))();
  IntColumn get timeOffsetMs => integer().withDefault(const Constant(0))();
}

// Iqama Settings Table (5 rows)
class IqamaSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get prayerName => text()(); // 'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'
  IntColumn get offsetMinutes => integer().withDefault(const Constant(10))();
  BoolColumn get isFixedTime => boolean().withDefault(const Constant(false))();
  TextColumn get fixedTime => text().nullable()(); // HH:mm format if fixed
}

// Prayer Times Cache Table (7+ days rolling cache)
class PrayerTimesCache extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()(); // yyyy-MM-dd
  TextColumn get fajr => text()();
  TextColumn get sunrise => text()();
  TextColumn get dhuhr => text()();
  TextColumn get asr => text()();
  TextColumn get maghrib => text()();
  TextColumn get isha => text()();
  IntColumn get calculatedAt => integer()();
  BoolColumn get isCurrent => boolean().withDefault(const Constant(false))();
}

class TimeVerificationTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lastKnownGoodTime => integer()();
  IntColumn get elapsedRealtimeAtSync => integer()();
  IntColumn get validRangeMin => integer()();
  IntColumn get validRangeMax => integer()();
  TextColumn get syncSource => text()();
  IntColumn get syncConfidence => integer()();
}

@DriftDatabase(tables: [MosqueConfig, IqamaSettings, PrayerTimesCache, TimeVerificationTable])
class MosqueDatabase extends _$MosqueDatabase {
  MosqueDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(timeVerificationTable);
      }
    },
  );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'mosque_display.db'));
      return NativeDatabase(file);
    });
  }

  // --- Time Verification ---
  Future<int> insertTimeVerification(TimeVerificationTableCompanion entry) {
    return into(timeVerificationTable).insert(entry);
  }

  Future<void> clearTimeVerification() {
    return delete(timeVerificationTable).go();
  }

  Stream<TimeVerificationTableData?> watchLatestTimeVerification() {
    return (select(timeVerificationTable)
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<TimeVerificationTableData?> getLatestTimeVerification() {
    return (select(timeVerificationTable)
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }
}

final databaseProvider = Provider<MosqueDatabase>((ref) {
  final db = MosqueDatabase();
  ref.onDispose(() => db.close());
  return db;
});
