import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../setup_controller.dart';

class MosqueInfoScreen extends ConsumerStatefulWidget {
  const MosqueInfoScreen({super.key});

  @override
  ConsumerState<MosqueInfoScreen> createState() => _MosqueInfoScreenState();
}

class _MosqueInfoScreenState extends ConsumerState<MosqueInfoScreen> {
  final _nameController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    final state = ref.read(setupControllerProvider);
    _nameController.text = state.mosqueName;
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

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
                      'Mosque Information',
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
                        Icons.mosque,
                        size: 80,
                        color: AppColors.primaryAccent,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Title
                      Text(
                        'Enter Mosque Name',
                        style: GoogleFonts.roboto(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        'This will be displayed at the top of the prayer times screen',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Input Field
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: TextField(
                          controller: _nameController,
                          style: GoogleFonts.roboto(
                            fontSize: 20,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'e.g., Al-Noor Mosque',
                            hintStyle: GoogleFonts.roboto(
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                          ),
                          onChanged: (value) {
                            ref.read(setupControllerProvider.notifier).setMosqueName(value);
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 60),
                      
                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: state.mosqueName.isNotEmpty
                              ? () {
                                  ref.read(setupControllerProvider.notifier).nextStep();
                                }
                              : null,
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
}
