import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../setup_controller.dart';

class PreferencesScreen extends ConsumerStatefulWidget {
  const PreferencesScreen({super.key});

  @override
  ConsumerState<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends ConsumerState<PreferencesScreen> {
  bool _isCompleting = false;

  @override
  Widget build(BuildContext context) {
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
                      'Preferences',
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
                
                const SizedBox(height: 60),
                
                // Content
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon
                      const Icon(
                        Icons.settings,
                        size: 80,
                        color: AppColors.primaryAccent,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Title
                      Text(
                        'Final Settings',
                        style: GoogleFonts.roboto(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        'Configure your display preferences',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 60),
                      
                      // Time Format Setting
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: AppColors.primaryAccent,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Time Format',
                                  style: GoogleFonts.roboto(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<bool>(
                                    title: Text(
                                      '12-Hour (AM/PM)',
                                      style: GoogleFonts.roboto(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    value: false,
                                    groupValue: state.use24Hour,
                                    onChanged: (value) {
                                      ref.read(setupControllerProvider.notifier)
                                          .setPreferences(use24Hour: value);
                                    },
                                    activeColor: AppColors.primaryAccent,
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<bool>(
                                    title: Text(
                                      '24-Hour',
                                      style: GoogleFonts.roboto(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    value: true,
                                    groupValue: state.use24Hour,
                                    onChanged: (value) {
                                      ref.read(setupControllerProvider.notifier)
                                          .setPreferences(use24Hour: value);
                                    },
                                    activeColor: AppColors.primaryAccent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Language Setting
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.language,
                                  color: AppColors.primaryAccent,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Language',
                                  style: GoogleFonts.roboto(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: Text(
                                      'English',
                                      style: GoogleFonts.roboto(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    value: 'en',
                                    groupValue: state.language,
                                    onChanged: (value) {
                                      ref.read(setupControllerProvider.notifier)
                                          .setPreferences(language: value);
                                    },
                                    activeColor: AppColors.primaryAccent,
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: Text(
                                      'العربية',
                                      style: GoogleFonts.roboto(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    value: 'ar',
                                    groupValue: state.language,
                                    onChanged: (value) {
                                      ref.read(setupControllerProvider.notifier)
                                          .setPreferences(language: value);
                                    },
                                    activeColor: AppColors.primaryAccent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 60),
                      
                      // Complete Setup Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _isCompleting ? null : _completeSetup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryAccent,
                            foregroundColor: AppColors.backgroundDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                          ),
                          child: _isCompleting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.backgroundDark,
                                  ),
                                )
                              : Text(
                                  'COMPLETE SETUP',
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
  
  Future<void> _completeSetup() async {
    setState(() {
      _isCompleting = true;
    });
    
    try {
      final success = await ref.read(setupControllerProvider.notifier).completeSetup();
      
      if (success) {
        // Navigate to main display screen
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/display');
        }
      } else {
        // Show error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Setup failed. Please try again.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      // Show error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Setup failed: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isCompleting = false;
      });
    }
  }
}
