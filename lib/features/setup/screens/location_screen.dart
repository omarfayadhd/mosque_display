import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/location_utils.dart';
import '../setup_controller.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final _latController = TextEditingController();
  final _lonController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final state = ref.read(setupControllerProvider);
    if (state.latitude != null && state.longitude != null) {
      _latController.text = state.latitude!.toString();
      _lonController.text = state.longitude!.toString();
    }
  }
  
  @override
  void dispose() {
    _latController.dispose();
    _lonController.dispose();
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
                      'Location Setup',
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
                        Icons.location_on,
                        size: 80,
                        color: AppColors.primaryAccent,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Title
                      Text(
                        'Set Mosque Location',
                        style: GoogleFonts.roboto(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        'Location is required for accurate prayer time calculations',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Auto-detect Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _getCurrentLocation,
                          icon: _isLoading 
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.backgroundDark,
                                  ),
                                )
                              : const Icon(Icons.my_location),
                          label: Text(
                            _isLoading ? 'Detecting...' : 'Auto-detect Location',
                            style: GoogleFonts.roboto(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentGreen,
                            foregroundColor: AppColors.backgroundDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Divider
                      Row(
                        children: [
                          const Expanded(child: Divider(color: AppColors.borderColor)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR',
                              style: GoogleFonts.roboto(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider(color: AppColors.borderColor)),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Manual Input
                      Text(
                        'Enter coordinates manually',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Latitude Input
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: TextField(
                          controller: _latController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Latitude',
                            labelStyle: GoogleFonts.roboto(
                              color: AppColors.textSecondary,
                            ),
                            hintText: 'e.g., 40.7128',
                            hintStyle: GoogleFonts.roboto(
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Longitude Input
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor),
                        ),
                        child: TextField(
                          controller: _lonController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Longitude',
                            labelStyle: GoogleFonts.roboto(
                              color: AppColors.textSecondary,
                            ),
                            hintText: 'e.g., -74.0060',
                            hintStyle: GoogleFonts.roboto(
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.error),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: GoogleFonts.roboto(
                              color: AppColors.error,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 40),
                      
                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _canContinue(state)
                              ? () {
                                  _saveLocation();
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
  
  bool _canContinue(SetupState state) {
    return state.latitude != null && state.longitude != null;
  }
  
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final position = await LocationUtils.getCurrentLocation();
      if (position != null) {
        ref.read(setupControllerProvider.notifier).setLocation(
          position.latitude,
          position.longitude,
        );
        _latController.text = position.latitude.toString();
        _lonController.text = position.longitude.toString();
      } else {
        setState(() {
          _errorMessage = 'Unable to detect location. Please enter coordinates manually.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Location detection failed: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _saveLocation() {
    final lat = double.tryParse(_latController.text);
    final lon = double.tryParse(_lonController.text);
    
    if (lat != null && lon != null) {
      ref.read(setupControllerProvider.notifier).setLocation(lat, lon);
    }
  }
}
