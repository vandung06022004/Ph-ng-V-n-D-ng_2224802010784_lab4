// lib/widgets/current_weather_card.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';
import '../utils/date_formatter.dart';

class CurrentWeatherCard extends StatelessWidget {
  final WeatherModel weather;
  final double Function(double) convertTemp;
  final String tempSymbol;

  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.convertTemp,
    required this.tempSymbol,
  });

  @override
  Widget build(BuildContext context) {
    final isNight =
        DateFormatter.isNight(weather.sunrise, weather.sunset);
    final gradient = AppColors.getGradient(weather.mainCondition,
        isNight: isNight);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // City name
          Text(
            '${weather.cityName}, ${weather.country}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('EEEE, d MMM yyyy').format(weather.dateTime),
            style:
                const TextStyle(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 16),

          // Weather icon
          CachedNetworkImage(
            imageUrl:
                'https://openweathermap.org/img/wn/${weather.icon}@4x.png',
            height: 120,
            width: 120,
            placeholder: (context, url) =>
                const CircularProgressIndicator(color: Colors.white),
            errorWidget: (context, url, error) =>
                const Icon(Icons.cloud, size: 80, color: Colors.white),
          ),

          // Temperature
          Text(
            '${convertTemp(weather.temperature).round()}$tempSymbol',
            style: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w200,
              color: Colors.white,
            ),
          ),

          // Description
          Text(
            weather.description.toUpperCase(),
            style: const TextStyle(
              fontSize: 18,
              letterSpacing: 1.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Cảm giác như ${convertTemp(weather.feelsLike).round()}$tempSymbol',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),

          const SizedBox(height: 20),

          // Min/Max temp
          if (weather.tempMin != null && weather.tempMax != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _tempChip(
                    '↓ ${convertTemp(weather.tempMin!).round()}$tempSymbol'),
                const SizedBox(width: 16),
                _tempChip(
                    '↑ ${convertTemp(weather.tempMax!).round()}$tempSymbol'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _tempChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: const TextStyle(color: Colors.white, fontSize: 14)),
    );
  }
}
