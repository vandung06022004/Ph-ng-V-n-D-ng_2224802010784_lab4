// lib/utils/constants.dart

import 'package:flutter/material.dart';

class AppColors {
  // Sunny / Clear
  static const List<Color> clearGradient = [
    Color(0xFF4A90E2),
    Color(0xFF87CEEB),
  ];

  // Rainy
  static const List<Color> rainGradient = [
    Color(0xFF4A5568),
    Color(0xFF718096),
  ];

  // Cloudy
  static const List<Color> cloudyGradient = [
    Color(0xFF6B7280),
    Color(0xFF9CA3AF),
  ];

  // Thunderstorm
  static const List<Color> thunderGradient = [
    Color(0xFF1F2937),
    Color(0xFF374151),
  ];

  // Snow
  static const List<Color> snowGradient = [
    Color(0xFFBFDBFE),
    Color(0xFFE0F2FE),
  ];

  // Night
  static const List<Color> nightGradient = [
    Color(0xFF1E1B4B),
    Color(0xFF312E81),
  ];

  // Default
  static const List<Color> defaultGradient = [
    Color(0xFF667EEA),
    Color(0xFF764BA2),
  ];

  static List<Color> getGradient(String condition, {bool isNight = false}) {
    if (isNight) return nightGradient;

    switch (condition.toLowerCase()) {
      case 'clear':
        return clearGradient;
      case 'rain':
      case 'drizzle':
        return rainGradient;
      case 'clouds':
        return cloudyGradient;
      case 'thunderstorm':
        return thunderGradient;
      case 'snow':
        return snowGradient;
      default:
        return defaultGradient;
    }
  }
}

class AppConstants {
  static const double cardBorderRadius = 20.0;
  static const double screenPadding = 20.0;
  static const double cardElevation = 4.0;
}
