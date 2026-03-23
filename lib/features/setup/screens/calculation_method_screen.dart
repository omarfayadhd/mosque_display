import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/prayer_methods.dart';
import '../setup_controller.dart';

class CalculationMethodScreen extends ConsumerWidget {
  const CalculationMethodScreen({super.key});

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
                      'Calculation Method',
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
                        Icons.calculate,
                        size: 80,
                        color: AppColors.primaryAccent,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Title
                      Text(
                        'Choose Calculation Method',
                        style: GoogleFonts.roboto(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        'Different methods are used in different regions for prayer time calculations',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Methods List
                      Expanded(
                        child: ListView.builder(
                          itemCount: PrayerMethods.methodNames.length,
                          itemBuilder: (context, index) {
                            final methodCode = PrayerMethods.methodNames.keys.elementAt(index);
                            final methodName = PrayerMethods.methodNames[methodCode]!;
                            final isSelected = state.calculationMethod == methodCode;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    ref.read(setupControllerProvider.notifier)
                                        .setCalculationMethod(methodCode);
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: isSelected 
                                          ? AppColors.primaryAccent.withOpacity(0.2)
                                          : AppColors.cardBackground,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected 
                                            ? AppColors.primaryAccent
                                            : AppColors.borderColor,
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Radio Button
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected 
                                                  ? AppColors.primaryAccent
                                                  : AppColors.borderColor,
                                              width: 2,
                                            ),
                                            color: isSelected 
                                                ? AppColors.primaryAccent
                                                : Colors.transparent,
                                          ),
                                          child: isSelected
                                              ? const Icon(
                                                  Icons.check,
                                                  color: AppColors.backgroundDark,
                                                  size: 16,
                                                )
                                              : null,
                                        ),
                                        
                                        const SizedBox(width: 16),
                                        
                                        // Method Info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                methodName,
                                                style: GoogleFonts.roboto(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                PrayerMethods.methodDescriptions[methodCode]!,
                                                style: GoogleFonts.roboto(
                                                  fontSize: 14,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 4,
                                                children: PrayerMethods.methodRegions[methodCode]!
                                                    .map((region) => Container(
                                                          padding: const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 4,
                                                          ),
                                                          decoration: BoxDecoration(
                                                            color: AppColors.primaryAccent.withOpacity(0.2),
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          child: Text(
                                                            region,
                                                            style: GoogleFonts.roboto(
                                                              fontSize: 12,
                                                              color: AppColors.primaryAccent,
                                                              fontWeight: FontWeight.w500,
                                                            ),
                                                          ),
                                                        ))
                                                    .toList(),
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
}
