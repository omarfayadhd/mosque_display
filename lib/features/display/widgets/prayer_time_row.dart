import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../../core/constants/colors.dart';
import 'prayer_icon.dart';


class PrayerTimeRow extends StatefulWidget {
  final String prayerName;
  final DateTime adhanTime;
  final DateTime iqamaTime;
  final bool isNext;
  final bool isPast;
  final bool use24Hour;
  final int currentLanguageIndex; // 0: English, 1: Arabic, 2: Malayalam
  
  static const Map<String, String> _prayerNamesArabic = {
    'fajr': 'الفجر',
    'dhuhr': 'الظهر',
    'asr': 'العصر',
    'maghrib': 'المغرب',
    'isha': 'العشاء',
  };
  
  static const Map<String, String> _prayerNamesMalayalam = {
    'fajr': 'ഫജർ',
    'dhuhr': 'ധുഹർ',
    'asr': 'അസർ',
    'maghrib': 'മഗ്‌റിബ്',
    'isha': 'ഇശാ',
  };
  
  const PrayerTimeRow({
    super.key,
    required this.prayerName,
    required this.adhanTime,
    required this.iqamaTime,
    required this.isNext,
    required this.isPast,
    required this.use24Hour,
    required this.currentLanguageIndex,
  });

  @override
  State<PrayerTimeRow> createState() => _PrayerTimeRowState();
}

class _PrayerTimeRowState extends State<PrayerTimeRow> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    if (widget.isNext) {
      _animationController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 4),
      )..repeat();
    }
  }
  
  @override
  void didUpdateWidget(PrayerTimeRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isNext != oldWidget.isNext) {
      if (widget.isNext) {
        // Initialize if switching from not-next to next
        if (!mounted) return;
        _animationController = AnimationController(
          vsync: this,
          duration: const Duration(seconds: 4),
        )..repeat();
      } else {
        // Stop and dispose if switching from next to not-next
        _animationController.stop();
        _animationController.dispose();
      }
    }
  }
  
  @override
  void dispose() {
    if (widget.isNext) {
      try {
        _animationController.dispose();
      } catch (_) {
        // Handle potential late init if dispose called before init
      }
    }
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final arabicName = PrayerTimeRow._prayerNamesArabic[widget.prayerName.toLowerCase()] ?? widget.prayerName;
    final malayalamName = PrayerTimeRow._prayerNamesMalayalam[widget.prayerName.toLowerCase()] ?? widget.prayerName;
    final adhanFormatted = _formatTime(widget.adhanTime);
    final iqamaFormatted = _formatTime(widget.iqamaTime);
    
    final Color adhanColor = widget.isNext 
        ? Colors.white 
        : (widget.isPast ? AppColors.prayerPast : AppColors.textPrimary);
    final Color iqamaColor = widget.isNext 
        ? Colors.white 
        : (widget.isPast ? AppColors.prayerPast : AppColors.textPrimary);
    
    final baseFontSize = screenHeight * 0.018;
    
    // Determine which language to show based on currentLanguageIndex
    String displayName;
    TextStyle nameStyle;
    
    switch (widget.currentLanguageIndex) {
      case 0: // English
        displayName = widget.prayerName.toUpperCase();
        nameStyle = GoogleFonts.roboto(
          fontSize: baseFontSize * 1.25,
          fontWeight: FontWeight.w600,
          color: widget.isNext ? Colors.white : (widget.isPast ? AppColors.prayerPast : AppColors.textPrimary),
          letterSpacing: 1.5,
        );
        break;
      case 1: // Arabic
        displayName = arabicName;
        nameStyle = GoogleFonts.notoSansArabic(
          fontSize: baseFontSize * 1.25,
          fontWeight: FontWeight.w600,
          color: widget.isNext ? Colors.white : AppColors.textPrimary,
          height: 1.2,
        );
        break;
      case 2: // Malayalam
        displayName = malayalamName;
        nameStyle = GoogleFonts.notoSans(
          fontSize: baseFontSize * 1.25,
          fontWeight: FontWeight.w600,
          color: widget.isNext ? Colors.white : AppColors.textPrimary,
          height: 1.2,
        );
        break;
      default:
        displayName = widget.prayerName.toUpperCase();
        nameStyle = GoogleFonts.roboto(
          fontSize: baseFontSize * 1.25,
          fontWeight: FontWeight.w600,
          color: widget.isNext ? Colors.white : (widget.isPast ? AppColors.prayerPast : AppColors.textPrimary),
          letterSpacing: 1.5,
        );
    }
    
    Widget container = Container(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015, horizontal: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: widget.isNext ? AppColors.cardBackgroundMuted : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderColor,
          width: 1,
        ),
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
                child: _buildTimeWithPeriod(adhanFormatted, adhanColor, baseFontSize),
              ),
            ),
          ),
          
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.only(left: screenHeight * 0.01),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrayerIcon(
                        prayerName: widget.prayerName,
                        size: baseFontSize * 2.2,
                        isPast: widget.isPast && !widget.isNext,
                        isNext: widget.isNext,
                      ),
                      SizedBox(width: baseFontSize * 0.5),
                      Text(
                        displayName,
                        style: nameStyle,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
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
                child: _buildTimeWithPeriod(iqamaFormatted, iqamaColor, baseFontSize),
              ),
            ),
          ),
        ],
      ),
    );
    
    if (widget.isNext) {
      return RepaintBoundary(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final value = _animationController.value;
            final shineWidth = 0.4;
            final startPos = (value - shineWidth).clamp(0.0, 1.0);
            final endPos = (value + shineWidth).clamp(0.0, 1.0);
            
            // Pre-calculate stops to avoid repeated calculations
            final stop1 = startPos;
            final stop2 = (startPos + shineWidth * 0.3).clamp(0.0, 1.0);
            final stop3 = (value - shineWidth * 0.1).clamp(0.0, 1.0);
            final stop4 = value.clamp(0.0, 1.0);
            final stop5 = (value + shineWidth * 0.1).clamp(0.0, 1.0);
            final stop6 = (endPos - shineWidth * 0.3).clamp(0.0, 1.0);
            final stop7 = endPos;
            
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [stop1, stop2, stop3, stop4, stop5, stop6, stop7],
                  colors: const [
                    AppColors.cardBackgroundMuted, // Teal
                    AppColors.cardBackgroundMuted, // Teal
                    Color(0xFF1D8EA8), // Lighter Teal highlight
                    Color(0xFF1D8EA8),
                    Color(0xFF1D8EA8),
                    AppColors.cardBackgroundMuted, // Teal
                    AppColors.cardBackgroundMuted, // Teal
                  ],
                ),
              ),
              padding: const EdgeInsets.all(2),
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: container,
          ),
        ),
      );
    }
    
    return container;
  }
  
  String _formatTime(DateTime time) {
    final timeFormat = DateFormat(widget.use24Hour ? 'HH:mm' : 'hh:mm');
    final formatted = timeFormat.format(time);
    
    if (widget.use24Hour) return formatted;
    
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$formatted $period';
  }
  
  Widget _buildTimeWithPeriod(String timeString, Color color, double baseFontSize) {
    if (widget.use24Hour || !timeString.contains('AM') && !timeString.contains('PM')) {
      return Text(
        timeString,
        style: GoogleFonts.robotoMono(
          fontSize: baseFontSize * 1.55,
          fontWeight: FontWeight.w700,
          color: color,
        ),
        textAlign: TextAlign.left,
      );
    }
    
    final parts = timeString.split(' ');
    final time = parts[0];
    final period = parts.length > 1 ? parts[1] : '';
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          time,
          style: GoogleFonts.robotoMono(
            fontSize: baseFontSize * 1.55,
            fontWeight: FontWeight.w700,
            color: color,
          ),
          textAlign: TextAlign.left,
        ),
        if (period.isNotEmpty) ...[
          SizedBox(width: baseFontSize * 0.2),
          Text(
            period,
            style: GoogleFonts.roboto(
              fontSize: baseFontSize * 1.0,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.left,
          ),
        ],
      ],
    );
  }
}

class _PrayerTimeValue extends StatelessWidget {
  final String labelEn;
  final String labelAr;
  final String value;
  final Color valueColor;
  final TextAlign align;
  final double baseFontSize;
  
  const _PrayerTimeValue({
    super.key,
    required this.labelEn,
    required this.labelAr,
    required this.value,
    required this.valueColor,
    required this.align,
    required this.baseFontSize,
  });
  
  @override
  Widget build(BuildContext context) {
    final crossAxis = align == TextAlign.start
        ? CrossAxisAlignment.start
        : align == TextAlign.end
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.center;
    
    final containsArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(value);
    final valueStyle = containsArabic
        ? GoogleFonts.notoSansArabic(
            fontSize: baseFontSize * 1.2,
            fontWeight: FontWeight.w600,
            color: valueColor,
          )
        : GoogleFonts.robotoMono(
            fontSize: baseFontSize * 1.4,
            fontWeight: FontWeight.w700,
            color: valueColor,
          );
    
    return Column(
      crossAxisAlignment: crossAxis,
      children: [
        Text(
          labelEn,
          style: GoogleFonts.roboto(
            fontSize: baseFontSize * 0.7,
            letterSpacing: 1.5,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          textAlign: align,
        ),
        SizedBox(height: baseFontSize * 0.2),
        Text(
          labelAr,
          style: GoogleFonts.notoSansArabic(
            fontSize: baseFontSize * 0.65,
            color: AppColors.textPrimary,
          ),
          textAlign: align,
        ),
        SizedBox(height: baseFontSize * 0.5),
        Text(
          value,
          style: valueStyle,
          textAlign: align,
        ),
      ],
    );
  }
}
