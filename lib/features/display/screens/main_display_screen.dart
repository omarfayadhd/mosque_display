import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:async';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/time_utils.dart';
import '../widgets/prayer_time_row.dart';
import '../widgets/current_time_widget.dart';
import '../widgets/hijri_date_widget.dart';
import '../../../core/utils/app_time.dart';
import '../widgets/mosque_header.dart';
import '../display_controller.dart';
import '../../../core/services/system_settings_service.dart';
import '../../../core/services/time_verification_service.dart';
import '../../../core/services/time_verification_service.dart';
import '../../../core/database/database.dart';

class MainDisplayScreen extends ConsumerStatefulWidget {
  const MainDisplayScreen({super.key});

  @override
  ConsumerState<MainDisplayScreen> createState() => _MainDisplayScreenState();
}

class _MainDisplayScreenState extends ConsumerState<MainDisplayScreen> {
  static const Map<String, String> _prayerNamesArabic = {
    'fajr': 'الفجر',
    'dhuhr': 'الظهر',
    'asr': 'العصر',
    'maghrib': 'المغرب',
    'isha': 'العشاء',
  };
  
  int _tapCount = 0;
  DateTime? _lastTapTime;
  int _currentLanguageIndex = 0; // 0: English, 1: Arabic, 2: Malayalam
  Timer? _languageRotationTimer;
  @override
  void initState() {
    super.initState();
    // Enable wakelock to keep screen on
    WakelockPlus.enable();
    // Start language rotation timer (only English and Arabic for footer)
    _languageRotationTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _currentLanguageIndex = (_currentLanguageIndex + 1) % 2; // Only cycle between 0 (English) and 1 (Arabic)
      });
    });
  }
  
  @override
  void dispose() {
    WakelockPlus.disable();
    _languageRotationTimer?.cancel();
    super.dispose();
  }
  
  void _handleTap() {
    // Settings access removed as per user request
  }
  
  @override
  Widget build(BuildContext context) {
    final displayState = ref.watch(displayControllerProvider);
    
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          // Do nothing
        },
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final screenHeight = constraints.maxHeight;
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenHeight * 0.02,
                        vertical: screenHeight * 0.015,
                      ),
                      child: displayState.when(
                        data: (state) => _buildDisplayContent(state),
                        loading: () => _buildLoadingContent(),
                        error: (error, stack) => _buildErrorContent(error),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Settings Icon in Top Left
            Positioned(
              top: MediaQuery.of(context).size.height * 0.02,
              left: MediaQuery.of(context).size.height * 0.02,
              child: IconButton(
                icon: Icon(Icons.settings, color: AppColors.primaryTeal.withOpacity(0.7), size: 18),
                onPressed: () => SystemSettingsService.openDateTimeSettings(context),
                padding: const EdgeInsets.all(8),
                splashRadius: 20,
              ),
            ),
            // Temporary Debug Overlay for Time Verification
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.02,
              left: MediaQuery.of(context).size.height * 0.02,
              child: Consumer(
                builder: (context, ref, child) {
                  final timeDb = ref.watch(timeVerificationStreamProvider);
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primaryTeal),
                    ),
                    child: timeDb.when(
                      data: (data) {
                        if (data == null) {
                          return const Text('Debug: No Sync Data', style: TextStyle(color: Colors.white, fontSize: 10));
                        }
                        return ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.of(context).size.height * 0.4,
                            maxWidth: 200,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Time Sync Debug Overlay', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                 Text('Source: ${data.syncSource} | Conf: ${data.syncConfidence}%', style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
                                 Text('Last Good: ${DateTime.fromMillisecondsSinceEpoch(data.lastKnownGoodTime)}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                                 displayState.when(
                                   data: (state) => Text('DB RTC: ${DateTime.fromMillisecondsSinceEpoch(state.lastKnownTime)}', style: const TextStyle(color: Colors.orangeAccent, fontSize: 11)),
                                   loading: () => const SizedBox.shrink(),
                                   error: (_, __) => const SizedBox.shrink(),
                                 ),
                                 Text('Elapsed Realtime At Sync: ${data.elapsedRealtimeAtSync}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                                 Text('Valid Range: ${data.validRangeMin} - ${data.validRangeMax}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                                const Divider(color: Colors.grey, height: 8),
                                Center(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final db = ref.read(databaseProvider);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Capturing Manual Sync Baseline...'), duration: Duration(seconds: 1)),
                                      );
                                      
                                      await TimeVerificationService.triggerFullSync(db);
                                      
                                      if (!mounted) return;
                                      
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('✅ Manual Sync Baseline Saved!'), backgroundColor: Colors.teal),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryTeal,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    child: const Text('MANUAL SYNC BASELINE'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      loading: () => const Text('Loading Debug Data...', style: TextStyle(color: Colors.white, fontSize: 10)),
                      error: (e, s) => Text('Error: $e', style: const TextStyle(color: Colors.red, fontSize: 10)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplayContent(DisplayState state) {
    final prayers = [
      _PrayerTimeData(
        name: 'Fajr',
        adhan: state.fajrAdhan,
        iqama: state.fajrIqama,
      ),
      _PrayerTimeData(
        name: 'Dhuhr',
        adhan: state.dhuhrAdhan,
        iqama: state.dhuhrIqama,
      ),
      _PrayerTimeData(
        name: 'Asr',
        adhan: state.asrAdhan,
        iqama: state.asrIqama,
      ),
      _PrayerTimeData(
        name: 'Maghrib',
        adhan: state.maghribAdhan,
        iqama: state.maghribIqama,
      ),
      _PrayerTimeData(
        name: 'Isha',
        adhan: state.ishaAdhan,
        iqama: state.ishaIqama,
      ),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MosqueHeader(),
        SizedBox(height: MediaQuery.of(context).size.height * 0.005),
        CurrentTimeWidget(
          use24Hour: state.use24HourFormat,
        ),
        const SizedBox(height: 8),
        HijriDateWidget(
          gregorianDate: AppTime.now(),
          use24Hour: state.use24HourFormat,
        ),
        const SizedBox(height: 20),
        _buildPrayerTableHeader(context),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: prayers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final prayer = prayers[index];
              final isNext = state.nextPrayer.name.toLowerCase() == prayer.name.toLowerCase();
              
              return PrayerTimeRow(
                prayerName: prayer.name,
                adhanTime: prayer.adhan,
                iqamaTime: prayer.iqama,
                isNext: isNext,
                isPast: state.isPrayerPast(prayer.name),
                use24Hour: state.use24HourFormat,
                currentLanguageIndex: _currentLanguageIndex,
              );
            },
          ),
        ),
        _buildInfoBar(context, state),
        SizedBox(height: MediaQuery.of(context).size.height * 0.005),
        _buildFooter(context),
      ],
    );
  }
  

  Widget _buildPrayerTableHeader(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final baseFontSize = screenHeight * 0.018;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: screenHeight * 0.02, vertical: screenHeight * 0.012),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.only(left: screenHeight * 0.01),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _PrayerHeaderLabel(
                  english: 'ADHAN',
                  arabic: 'الأذان',
                  malayalam: 'അസാൻ',
                  textAlign: TextAlign.left,
                  baseFontSize: baseFontSize,
                  currentLanguageIndex: _currentLanguageIndex,
                ),
              ),
            ),
          ),
          
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.only(left: screenHeight * 0.01),
              child: Align(
                alignment: Alignment.center,
                child: _PrayerHeaderLabel(
                  english: 'PRAYER',
                  arabic: 'الصلاة',
                  malayalam: 'നമസ്കാരം',
                  textAlign: TextAlign.center,
                  baseFontSize: baseFontSize,
                  currentLanguageIndex: _currentLanguageIndex,
                ),
              ),
            ),
          ),
          
          SizedBox(width: screenHeight * 0.015),
          
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.only(left: screenHeight * 0.01),
              child: Align(
                alignment: Alignment.centerRight,
                child: _PrayerHeaderLabel(
                  english: 'IQAMA',
                  arabic: 'الإقامة',
                  malayalam: 'ഇഖാമ',
                  textAlign: TextAlign.right,
                  baseFontSize: baseFontSize,
                  currentLanguageIndex: _currentLanguageIndex,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoBar(BuildContext context, DisplayState state) {
    final screenHeight = MediaQuery.of(context).size.height;
    final sunriseTime = DateFormat('HH:mm').format(state.sunrise);
    final nextPrayer = state.nextPrayer;
    final timeUntilNext = TimeUtils.getTimeUntilNextPrayer(nextPrayer.time);
    final iqamaDelay = state.iqamaDelay(nextPrayer.name);
    final nextPrayerArabic = _prayerNamesArabic[nextPrayer.name.toLowerCase()] ?? nextPrayer.name;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: screenHeight * 0.02, vertical: screenHeight * 0.008),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: _InfoTile(
              labelEn: 'SUNRISE',
              labelAr: 'الشروق',
              labelMl: 'സൂര്യോദയം',
              primaryValue: sunriseTime,
              alignment: TextAlign.left,
              baseFontSize: screenHeight * 0.018,
              currentLanguageIndex: _currentLanguageIndex,
            ),
          ),
          SizedBox(width: screenHeight * 0.015),
          Container(
            width: 1,
            height: screenHeight * 0.05,
            color: Colors.white54,
          ),
          SizedBox(width: screenHeight * 0.015),
          Expanded(
            child: _InfoTile(
              labelEn: 'NEXT PRAYER',
              labelAr: 'الصلاة التالية',
              labelMl: 'അടുത്ത നമസ്കാരം',
              primaryValue: nextPrayerArabic,
              secondaryValue: _formatDuration(timeUntilNext, removeSpaces: true),
              alignment: TextAlign.center,
              baseFontSize: screenHeight * 0.018,
              currentLanguageIndex: _currentLanguageIndex,
              showValuesParallel: true,
            ),
          ),
          SizedBox(width: screenHeight * 0.015),
          Container(
            width: 1,
            height: screenHeight * 0.05,
            color: Colors.white54,
          ),
          SizedBox(width: screenHeight * 0.015),
          Expanded(
            child: _InfoTile(
              labelEn: 'IQAMA DELAY',
              labelAr: 'تأخير الإقامة',
              labelMl: 'ഇഖാമ ഡിലേ',
              primaryValue: _formatDuration(iqamaDelay, includeHours: false, minuteSuffix: 'min'),
              alignment: TextAlign.right,
              baseFontSize: screenHeight * 0.018,
              currentLanguageIndex: _currentLanguageIndex,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFooter(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final fontSize = screenHeight * 0.012;
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenHeight * 0.02),
      child: Text(
        '© 2025 Mosque Display System',
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontSize: fontSize,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }
  
  String _formatDuration(Duration duration, {bool includeHours = true, String minuteSuffix = 'm', bool removeSpaces = false}) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    
    final segments = <String>[];
    if (includeHours && hours > 0) {
      segments.add(removeSpaces ? '${hours}h' : '$hours h');
    }
    if (minutes > 0 || segments.isEmpty) {
      segments.add(removeSpaces ? '$minutes$minuteSuffix' : '$minutes $minuteSuffix');
    }
    
    if (removeSpaces) {
      // Join with a small space between hour and minute
      return segments.join(' ');
    }
    return segments.join(' ');
  }
  
  Widget _buildLoadingContent() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.primaryAccent,
          ),
          SizedBox(height: 16),
          Text(
            'Loading Prayer Times...',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildErrorContent(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: 64,
          ),
          const SizedBox(height: 16),
          const Text(
            'Error Loading Prayer Times',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(displayControllerProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _PrayerTimeData {
  final String name;
  final DateTime adhan;
  final DateTime iqama;
  
  const _PrayerTimeData({
    required this.name,
    required this.adhan,
    required this.iqama,
  });
}

class _PrayerHeaderLabel extends StatelessWidget {
  final String english;
  final String arabic;
  final String malayalam;
  final TextAlign textAlign;
  final double baseFontSize;
  final int currentLanguageIndex;
  
  const _PrayerHeaderLabel({
    super.key,
    required this.english,
    required this.arabic,
    required this.malayalam,
    required this.textAlign,
    required this.baseFontSize,
    required this.currentLanguageIndex,
  });
  
  @override
  Widget build(BuildContext context) {
    CrossAxisAlignment crossAxisAlignment;
    
    switch (textAlign) {
      case TextAlign.start:
        crossAxisAlignment = CrossAxisAlignment.start;
        break;
      case TextAlign.end:
        crossAxisAlignment = CrossAxisAlignment.end;
        break;
      default:
        crossAxisAlignment = CrossAxisAlignment.center;
    }
    
    String currentLabel;
    TextStyle labelStyle;
    
    switch (currentLanguageIndex) {
      case 0: // English
        currentLabel = english;
        labelStyle = GoogleFonts.roboto(
          fontSize: baseFontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: Colors.white,
        );
        break;
      case 1: // Arabic
        currentLabel = arabic;
        labelStyle = GoogleFonts.notoSansArabic(
          fontSize: baseFontSize,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        );
        break;
      case 2: // Malayalam
        currentLabel = malayalam;
        labelStyle = GoogleFonts.notoSans(
          fontSize: baseFontSize,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        );
        break;
      default:
        currentLabel = english;
        labelStyle = GoogleFonts.roboto(
          fontSize: baseFontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: Colors.white,
        );
    }
    
    return Text(
      currentLabel,
      style: labelStyle,
      textAlign: textAlign,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String labelEn;
  final String labelAr;
  final String labelMl;
  final String primaryValue;
  final String? secondaryValue;
  final TextAlign alignment;
  final double baseFontSize;
  final int currentLanguageIndex;
  final bool showValuesParallel;
  
  const _InfoTile({
    super.key,
    required this.labelEn,
    required this.labelAr,
    required this.labelMl,
    required this.primaryValue,
    this.secondaryValue,
    required this.alignment,
    required this.baseFontSize,
    required this.currentLanguageIndex,
    this.showValuesParallel = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final isNumericValue = RegExp(r'^[0-9:\s]+$').hasMatch(primaryValue);
    final containsArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(primaryValue);
    
    CrossAxisAlignment crossAxis;
    switch (alignment) {
      case TextAlign.start:
        crossAxis = CrossAxisAlignment.start;
        break;
      case TextAlign.end:
        crossAxis = CrossAxisAlignment.end;
        break;
      default:
        crossAxis = CrossAxisAlignment.center;
    }
    
    TextStyle primaryStyle;
    if (isNumericValue) {
      primaryStyle = GoogleFonts.robotoMono(
        fontSize: baseFontSize * 1.45,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      );
    } else if (containsArabic) {
      primaryStyle = GoogleFonts.notoSansArabic(
        fontSize: baseFontSize * 1.25,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        height: 1.2,
      );
    } else {
      primaryStyle = GoogleFonts.roboto(
        fontSize: baseFontSize * 1.25,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.5,
      );
    }
    
    // Determine which label to show based on currentLanguageIndex
    // 0: English, 1: Arabic (Malayalam removed for footer)
    String currentLabel;
    TextStyle labelStyle;
    
    switch (currentLanguageIndex) {
      case 0: // English
        currentLabel = labelEn;
        labelStyle = GoogleFonts.roboto(
          fontSize: baseFontSize * 0.8,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: Colors.white,
        );
        break;
      case 1: // Arabic
        currentLabel = labelAr;
        labelStyle = GoogleFonts.notoSansArabic(
          fontSize: baseFontSize * 0.8,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        );
        break;
      default:
        currentLabel = labelEn;
        labelStyle = GoogleFonts.roboto(
          fontSize: baseFontSize * 0.8,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: Colors.white,
        );
    }
    
    if (showValuesParallel && secondaryValue != null) {
      // Show values side by side for Next Prayer
      return Column(
        crossAxisAlignment: crossAxis,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            currentLabel,
            style: labelStyle,
            textAlign: alignment,
          ),
          SizedBox(height: baseFontSize * 0.4),
          Row(
            mainAxisAlignment: alignment == TextAlign.left
                ? MainAxisAlignment.start
                : alignment == TextAlign.right
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.center,
            children: [
              Text(
                primaryValue,
                style: primaryStyle,
                textAlign: alignment,
              ),
              SizedBox(width: baseFontSize * 0.5),
              Text(
                secondaryValue!,
                style: GoogleFonts.robotoMono(
                  fontSize: baseFontSize * 0.95,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                textAlign: alignment,
              ),
            ],
          ),
        ],
      );
    }
    
    return Column(
      crossAxisAlignment: crossAxis,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          currentLabel,
          style: labelStyle,
          textAlign: alignment,
        ),
        SizedBox(height: baseFontSize * 0.4),
        Text(
          primaryValue,
          style: primaryStyle,
          textAlign: alignment,
        ),
        if (secondaryValue != null) ...[
          SizedBox(height: baseFontSize * 0.25),
          Text(
            secondaryValue!,
            style: GoogleFonts.roboto(
              fontSize: baseFontSize * 0.75,
              color: Colors.white,
            ),
            textAlign: alignment,
          ),
        ],
      ],
    );
  }
}
