import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../core/database/database.dart';
import '../../core/utils/prayer_calculator.dart';
import '../../core/constants/app_constants.dart';

class SetupState {
  final int currentStep;
  final String mosqueName;
  final double? latitude;
  final double? longitude;
  final String calculationMethod;
  final Map<String, int> iqamaOffsets;
  final bool use24Hour;
  final String language;
  
  SetupState({
    this.currentStep = 0,
    this.mosqueName = '',
    this.latitude,
    this.longitude,
    this.calculationMethod = 'MWL',
    Map<String, int>? iqamaOffsets,
    this.use24Hour = false,
    this.language = 'en',
  }) : iqamaOffsets = iqamaOffsets ?? Map.from(AppConstants.defaultIqamaOffsets);
  
  SetupState copyWith({
    int? currentStep,
    String? mosqueName,
    double? latitude,
    double? longitude,
    String? calculationMethod,
    Map<String, int>? iqamaOffsets,
    bool? use24Hour,
    String? language,
  }) {
    return SetupState(
      currentStep: currentStep ?? this.currentStep,
      mosqueName: mosqueName ?? this.mosqueName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      iqamaOffsets: iqamaOffsets ?? this.iqamaOffsets,
      use24Hour: use24Hour ?? this.use24Hour,
      language: language ?? this.language,
    );
  }
}

class SetupController extends StateNotifier<SetupState> {
  final MosqueDatabase db;
  
  SetupController(this.db) : super(SetupState());
  
  void nextStep() {
    state = state.copyWith(currentStep: state.currentStep + 1);
  }
  
  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }
  
  void setMosqueName(String name) {
    state = state.copyWith(mosqueName: name);
  }
  
  void setLocation(double lat, double lon) {
    state = state.copyWith(latitude: lat, longitude: lon);
  }
  
  void setCalculationMethod(String method) {
    state = state.copyWith(calculationMethod: method);
  }
  
  void setIqamaOffset(String prayer, int minutes) {
    final newOffsets = Map<String, int>.from(state.iqamaOffsets);
    newOffsets[prayer] = minutes;
    state = state.copyWith(iqamaOffsets: newOffsets);
  }
  
  void setPreferences({bool? use24Hour, String? language}) {
    state = state.copyWith(
      use24Hour: use24Hour,
      language: language,
    );
  }
  
  Future<bool> completeSetup() async {
    try {
      // Save mosque config
      await db.into(db.mosqueConfig).insert(
        MosqueConfigCompanion.insert(
          name: state.mosqueName,
          latitude: state.latitude!,
          longitude: state.longitude!,
          calculationMethod: state.calculationMethod,
          timezone: DateTime.now().timeZoneName,
          setupCompleted: const Value(true),
          use24HourFormat: Value(state.use24Hour),
          language: Value(state.language),
          createdAt: DateTime.now().millisecondsSinceEpoch,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      
      // Save Iqama settings
      for (final entry in state.iqamaOffsets.entries) {
        await db.into(db.iqamaSettings).insert(
          IqamaSettingsCompanion.insert(
            prayerName: entry.key,
            offsetMinutes: Value(entry.value),
            isFixedTime: const Value(false),
          ),
        );
      }
      
      // Calculate initial prayer times
      final config = await db.select(db.mosqueConfig).getSingle();
      await PrayerCalculator.calculateAndCacheWeeklyTimes(
        db: db,
        config: config,
      );
      
      return true;
    } catch (e) {
      return false;
    }
  }
}

final setupControllerProvider = StateNotifierProvider<SetupController, SetupState>((ref) {
  final db = MosqueDatabase();
  return SetupController(db);
});
