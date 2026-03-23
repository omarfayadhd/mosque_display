import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class MosqueHeader extends StatelessWidget {
  const MosqueHeader({super.key});
  
  static const String arabicName = 'مسجد الجمعة السلفي';
  
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final h1FontSize = screenHeight * 0.06;
    
    return Padding(
      padding: EdgeInsets.only(
        left: screenHeight * 0.02,
        right: screenHeight * 0.02,
        top: screenHeight * 0.02,
        bottom: screenHeight * 0.005,
      ),
      child: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentGold,
            AppColors.textPrimary,
            AppColors.accentGold.withOpacity(0.8),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds),
        child: Text(
          arabicName,
          style: TextStyle(
            fontFamily: 'NotoNaskhArabic',
            fontSize: h1FontSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
