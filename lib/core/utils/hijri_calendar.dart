import 'package:hijri/hijri_calendar.dart';

class HijriCalendarUtil {
  /// Convert Gregorian date to Hijri
  static String getHijriDate(DateTime gregorianDate) {
    // Convert to Hijri using hijri package
    final hijri = HijriCalendar.fromDate(gregorianDate);
    
    final monthName = _getHijriMonthName(hijri.hMonth);
    final day = hijri.hDay;
    final year = hijri.hYear;
    
    return '$day $monthName $year AH';
  }
  
  /// Get Arabic name of Hijri month
  static String _getHijriMonthName(int month) {
    const months = [
      'Muharram',
      'Safar',
      'Rabi\' al-Awwal',
      'Rabi\' al-Thani',
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      'Sha\'ban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qi\'dah',
      'Dhu al-Hijjah',
    ];
    return months[month - 1];
  }
  
  /// Get Arabic month names for localization
  static String getHijriMonthNameArabic(int month) {
    const monthsAr = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الثاني',
      'جمادى الأولى',
      'جمادى الثانية',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    return monthsAr[month - 1];
  }
  
  /// Get Hijri date in Arabic
  static String getHijriDateArabic(DateTime gregorianDate) {
    final hijri = HijriCalendar.fromDate(gregorianDate);
    
    final monthName = getHijriMonthNameArabic(hijri.hMonth);
    final day = hijri.hDay;
    final year = hijri.hYear;
    
    return '$day $monthName $year هـ';
  }
  
  /// Get current Hijri year
  static int getCurrentHijriYear() {
    final hijri = HijriCalendar.now();
    return hijri.hYear;
  }
  
  /// Get current Hijri month
  static int getCurrentHijriMonth() {
    final hijri = HijriCalendar.now();
    return hijri.hMonth;
  }
  
  /// Get current Hijri day
  static int getCurrentHijriDay() {
    final hijri = HijriCalendar.now();
    return hijri.hDay;
  }
  
  /// Check if current date is in Ramadan
  static bool isRamadan() {
    return getCurrentHijriMonth() == 9; // Ramadan is the 9th month
  }
  
  /// Check if current date is in the last 10 days of Ramadan
  static bool isLastTenDaysOfRamadan() {
    if (!isRamadan()) return false;
    return getCurrentHijriDay() >= 21;
  }
}
