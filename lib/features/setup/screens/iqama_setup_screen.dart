import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../setup_controller.dart';

class IqamaSetupScreen extends ConsumerWidget {
  const IqamaSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(setupControllerProvider);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        ref.read(setupControllerProvider.notifier).previousStep();
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.textPrimary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Iqama Settings',
                      style: GoogleFonts.roboto(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                // Progress Indicator
                LinearProgressIndicator(
                  value: (state.currentStep + 1) / 5,
                  backgroundColor: AppColors.borderColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryAccent),
                  minHeight: 8,
                ),
                
                const SizedBox(height: 40),
                
                // Content
                Expanded(
                  child: Column(
                    children: [
                      // Icon
                      const Icon(
                        Icons.schedule,
                        size: 80,
                        color: AppColors.primaryAccent,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Title
                      Text(
                        'Set Iqama Times',
                        style: GoogleFonts.roboto(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        'Iqama is the time when the congregation prayer begins',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Iqama Settings List
                      Expanded(
                        child: ListView.builder(
                          itemCount: AppConstants.prayerNames.length,
                          itemBuilder: (context, index) {
                            final prayer = AppConstants.prayerNames[index];
                            final displayName = AppConstants.prayerDisplayNames[prayer]!;
                            final offset = state.iqamaOffsets[prayer] ?? 10;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderColor),
                              ),
                              child: Column(
                                children: [
                                  // Prayer Name
                                  Row(
                                    children: [
                                      Icon(
                                        _getPrayerIcon(prayer),
                                        color: AppColors.primaryAccent,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        displayName,
                                        style: GoogleFonts.roboto(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: 16),
                                  
                                  // Offset Setting
                                  Row(
                                    children: [
                                      Text(
                                        'Minutes after Adhan:',
                                        style: GoogleFonts.roboto(
                                          fontSize: 16,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        width: 80,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppColors.backgroundDark,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.borderColor),
                                        ),
                                        child: Row(
                                          children: [
                                            IconButton(
                                              onPressed: () {
                                                if (offset > 0) {
                                                  ref.read(setupControllerProvider.notifier)
                                                      .setIqamaOffset(prayer, offset - 1);
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.remove,
                                                color: AppColors.textPrimary,
                                                size: 20,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                offset.toString(),
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.roboto(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                if (offset < 60) {
                                                  ref.read(setupControllerProvider.notifier)
                                                      .setIqamaOffset(prayer, offset + 1);
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.add,
                                                color: AppColors.textPrimary,
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(setupControllerProvider.notifier).nextStep();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryAccent,
                            foregroundColor: AppColors.backgroundDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                          ),
                          child: Text(
                            'CONTINUE',
                            style: GoogleFonts.roboto(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  IconData _getPrayerIcon(String prayer) {
    switch (prayer) {
      case 'fajr':
        return Icons.wb_sunny;
      case 'dhuhr':
        return Icons.wb_sunny_outlined;
      case 'asr':
        return Icons.wb_twilight;
      case 'maghrib':
        return Icons.wb_sunny_outlined;
      case 'isha':
        return Icons.nightlight_round;
      default:
        return Icons.schedule;
    }
  }
}
