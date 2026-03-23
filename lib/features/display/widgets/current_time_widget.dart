import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../../core/constants/colors.dart';
import '../../../core/utils/app_time.dart';

class CurrentTimeWidget extends StatefulWidget {
  final bool use24Hour;
  
  const CurrentTimeWidget({
    super.key,
    required this.use24Hour,
  });
  
  @override
  State<CurrentTimeWidget> createState() => _CurrentTimeWidgetState();
}

class _CurrentTimeWidgetState extends State<CurrentTimeWidget> {
  late Timer _timer;
  late DateTime _currentTime;
  
  @override
  void initState() {
    super.initState();
    _currentTime = AppTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = AppTime.now();
      });
    });
  }
  
  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final hourMinuteFormat = widget.use24Hour 
        ? DateFormat('HH:mm')
        : DateFormat('hh:mm');
    final secondsFormat = DateFormat('ss');
    final periodFormat = DateFormat('a');
    
    final hoursMinutes = hourMinuteFormat.format(_currentTime);
    final seconds = secondsFormat.format(_currentTime);
    final period = widget.use24Hour ? '' : periodFormat.format(_currentTime);
    
    final mainTimeSize = screenHeight * 0.08;
    final secondsSize = screenHeight * 0.035;
    final periodSize = screenHeight * 0.025;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
            Text(
              hoursMinutes,
              style: GoogleFonts.roboto(
                fontSize: mainTimeSize,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: 2.0,
                shadows: [
                  Shadow(
                    color: AppColors.primaryAccent.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 0),
                  ),
                  Shadow(
                    color: AppColors.primaryAccent.withOpacity(0.2),
                    blurRadius: 25,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            ),
            Text(
              ':$seconds',
              style: GoogleFonts.roboto(
                fontSize: secondsSize,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryAccent,
                letterSpacing: 1.0,
                shadows: [
                  Shadow(
                    color: AppColors.primaryAccent.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 0),
                  ),
                  Shadow(
                    color: AppColors.primaryAccent.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            ),
        if (period.isNotEmpty) ...[
          SizedBox(width: screenHeight * 0.01),
          Text(
            period.toUpperCase(),
            style: GoogleFonts.roboto(
              fontSize: periodSize * 0.7,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: 2.0,
              shadows: [
                Shadow(
                  color: AppColors.primaryAccent.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
