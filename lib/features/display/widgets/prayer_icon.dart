import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class PrayerIcon extends StatelessWidget {
  final String prayerName;
  final double size;
  final bool isPast;
  final bool isNext;

  const PrayerIcon({
    super.key,
    required this.prayerName,
    required this.size,
    this.isPast = false,
    this.isNext = false,
  });

  static String _assetFor(String name) {
    switch (name.toLowerCase()) {
      case 'fajr':    return 'assets/images/Icons/Fajr_Icon.png';
      case 'dhuhr':   return 'assets/images/Icons/Dhuhr_Icon.png';
      case 'asr':     return 'assets/images/Icons/Asr_Icon.png';
      case 'maghrib': return 'assets/images/Icons/Maghrib_Icon.png';
      case 'isha':    return 'assets/images/Icons/Isha_Icon.png';
      default:        return 'assets/images/Icons/Dhuhr_Icon.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Icons are always gold as requested
    final tintColor = AppColors.accentGold;
    
    return Opacity(
      opacity: isPast ? 0.35 : 1.0,
      child: Image.asset(
        _assetFor(prayerName),
        width: size,
        height: size,
        fit: BoxFit.contain,
        color: tintColor,
        colorBlendMode: BlendMode.srcIn,
      ),
    );
  }
}
