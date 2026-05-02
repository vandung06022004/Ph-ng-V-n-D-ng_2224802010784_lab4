// lib/widgets/hourly_forecast_list.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/forecast_model.dart';
import '../utils/date_formatter.dart';

class HourlyForecastList extends StatelessWidget {
  final List<ForecastModel> forecasts;
  final double Function(double) convertTemp;
  final String tempSymbol;
  final bool is24h;

  const HourlyForecastList({
    super.key,
    required this.forecasts,
    required this.convertTemp,
    required this.tempSymbol,
    required this.is24h,
  });

  @override
  Widget build(BuildContext context) {
    if (forecasts.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.access_time, color: Colors.white70, size: 18),
              SizedBox(width: 6),
              Text(
                'DỰ BÁO THEO GIỜ',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: forecasts.map((f) => _HourlyItem(
                forecast: f,
                convertTemp: convertTemp,
                tempSymbol: tempSymbol,
                is24h: is24h,
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyItem extends StatelessWidget {
  final ForecastModel forecast;
  final double Function(double) convertTemp;
  final String tempSymbol;
  final bool is24h;

  const _HourlyItem({
    required this.forecast,
    required this.convertTemp,
    required this.tempSymbol,
    required this.is24h,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Text(
            DateFormatter.formatTime(forecast.dateTime, is24h: is24h),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          CachedNetworkImage(
            imageUrl:
                'https://openweathermap.org/img/wn/${forecast.icon}@2x.png',
            height: 40,
            width: 40,
            placeholder: (c, u) => const SizedBox(
              height: 40,
              width: 40,
              child: CircularProgressIndicator(strokeWidth: 1, color: Colors.white),
            ),
            errorWidget: (c, u, e) =>
                const Icon(Icons.cloud, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            '${convertTemp(forecast.temperature).round()}$tempSymbol',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (forecast.pop != null && forecast.pop! > 0)
            Text(
              '${(forecast.pop! * 100).round()}%',
              style: const TextStyle(color: Colors.lightBlueAccent, fontSize: 11),
            ),
        ],
      ),
    );
  }
}
