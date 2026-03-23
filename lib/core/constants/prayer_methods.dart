import 'package:adhan/adhan.dart';

class PrayerMethods {
  static const Map<String, String> methodNames = {
    'MWL': 'Muslim World League',
    'ISNA': 'Islamic Society of North America', 
    'EGYPT': 'Egyptian General Authority of Survey',
    'MAKKAH': 'Umm Al-Qura University, Makkah',
    'KARACHI': 'University of Islamic Sciences, Karachi',
    'KERALA': 'Kerala (University of Karachi Standard)'
  };
  
  static const Map<String, String> methodDescriptions = {
    'MWL': 'Global standard method used by most Islamic countries',
    'ISNA': 'Recommended for North America and Canada',
    'EGYPT': 'Used in Egypt and some African countries',
    'MAKKAH': 'Official method for Saudi Arabia',
    'KARACHI': 'Used in Pakistan and some South Asian countries',
    'KERALA': 'Standard for Kerala (Karachi method with Shafi adjustment)'
  };
  
  static const Map<String, List<String>> methodRegions = {
    'MWL': ['Global', 'Europe', 'Middle East', 'Asia'],
    'ISNA': ['North America', 'Canada'],
    'EGYPT': ['Egypt', 'Africa', 'Middle East'],
    'MAKKAH': ['Saudi Arabia', 'Gulf States'],
    'KARACHI': ['Pakistan', 'India', 'Bangladesh', 'South Asia'],
    'KERALA': ['Kerala', 'South India']
  };
  
  static CalculationParameters getCalculationParameters(String methodCode) {
    switch (methodCode) {
      case 'MWL':
        return CalculationMethod.muslim_world_league.getParameters();
      case 'ISNA':
        return CalculationMethod.north_america.getParameters();
      case 'EGYPT':
        return CalculationMethod.egyptian.getParameters();
      case 'MAKKAH':
        return CalculationMethod.umm_al_qura.getParameters();
      case 'KARACHI':
        return CalculationMethod.karachi.getParameters();
      case 'KERALA':
        return CalculationMethod.karachi.getParameters()
          ..madhab = Madhab.shafi;
      default:
        return CalculationMethod.muslim_world_league.getParameters();
    }
  }
  
  static String getRecommendedMethod(double latitude, double longitude) {
    // Simple geographic recommendation logic
    if (latitude >= 25 && latitude <= 50 && longitude >= -125 && longitude <= -65) {
      return 'ISNA'; // North America
    } else if (latitude >= 20 && latitude <= 30 && longitude >= 25 && longitude <= 35) {
      return 'EGYPT'; // Egypt region
    } else if (latitude >= 15 && latitude <= 30 && longitude >= 35 && longitude <= 55) {
      return 'MAKKAH'; // Saudi Arabia/Gulf region
    } else if (latitude >= 20 && latitude <= 40 && longitude >= 60 && longitude <= 80) {
      return 'KARACHI'; // Pakistan/South Asia region
    } else if (latitude >= 8 && latitude <= 13 && longitude >= 74 && longitude <= 78) {
      return 'KERALA'; // Kerala region approximation
    } else {
      return 'MWL'; // Default to Muslim World League
    }
  }
}
