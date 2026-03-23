import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/constants/colors.dart';

class CountdownTimer extends StatelessWidget {
  final String nextPrayerName;
  final DateTime nextPrayerTime;
  
  const CountdownTimer({
    super.key,
    required this.nextPrayerName,
    required this.nextPrayerTime,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 40),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderColorHighlight,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'NEXT PRAYER: $nextPrayerName',
            style: GoogleFonts.roboto(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: AppColors.prayerNext,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder<Duration>(
            stream: TimeUtils.countdownStream(nextPrayerTime),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator(
                  color: AppColors.primaryAccent,
                );
              }
              
              final countdown = TimeUtils.formatCountdown(snapshot.data ?? Duration.zero);
              
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    color: AppColors.textPrimary,
                    size: 36,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    countdown,
                    style: GoogleFonts.robotoMono(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: 4.0,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
