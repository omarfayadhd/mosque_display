import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../setup_controller.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Icon/Logo
                const Icon(
                  Icons.mosque,
                  size: 120,
                  color: AppColors.primaryAccent,
                ),
                
                const SizedBox(height: 40),
                
                // Welcome Title
                Text(
                  'Welcome to',
                  style: GoogleFonts.roboto(
                    fontSize: 32,
                    color: AppColors.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Text(
                  'MOSQUE DISPLAY',
                  style: GoogleFonts.cinzel(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: 4.0,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Description
                Text(
                  'Set up your mosque\'s prayer times display system',
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 60),
                
                // Features List
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Column(
                    children: [
                      _buildFeatureItem('🕌 Automatic Prayer Time Calculations'),
                      const SizedBox(height: 12),
                      _buildFeatureItem('⏰ Real-time Countdown Timers'),
                      const SizedBox(height: 12),
                      _buildFeatureItem('📅 Hijri Calendar Integration'),
                      const SizedBox(height: 12),
                      _buildFeatureItem('🌐 100% Offline Operation'),
                      const SizedBox(height: 12),
                      _buildFeatureItem('🔄 Auto-start on Device Boot'),
                    ],
                  ),
                ),
                
                const SizedBox(height: 60),
                
                // Start Button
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
                      'START SETUP',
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
        ),
      ),
    );
  }
  
  Widget _buildFeatureItem(String text) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle,
          color: AppColors.accentGreen,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.roboto(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
