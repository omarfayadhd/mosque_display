import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/hijri_calendar.dart';
import '../../../core/constants/colors.dart';

class HijriDateWidget extends StatelessWidget {
  final DateTime gregorianDate;
  final bool use24Hour;
  
  const HijriDateWidget({
    super.key,
    required this.gregorianDate,
    required this.use24Hour,
  });
  
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final gregorianFormat = DateFormat('EEEE, d MMMM yyyy');
    final hijriDate = HijriCalendarUtil.getHijriDate(gregorianDate);
    final fontSize = screenHeight * 0.018;
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenHeight * 0.015),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: gregorianFormat.format(gregorianDate),
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            TextSpan(
              text: '   |   ',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
            TextSpan(
              text: hijriDate,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
                color: AppColors.primaryAccent,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
