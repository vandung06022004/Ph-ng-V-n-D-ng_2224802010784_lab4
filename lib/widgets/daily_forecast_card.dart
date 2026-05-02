// lib/widgets/daily_forecast_card.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/forecast_model.dart';
import '../utils/date_formatter.dart';

class DailyForecastCard extends StatelessWidget {
  final List<ForecastModel> forecasts;
  final double Function(double) convertTemp;
  final String tempSymbol;

  const DailyForecastCard({
    super.key,
    required this.forecasts,
    required this.convertTemp,
    required this.tempSymbol,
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
              Icon(Icons.calendar_today, color: Colors.white70, size: 18),
              SizedBox(width: 6),
              Text(
                'DỰ BÁO 5 NGÀY',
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
          ...forecasts.map((f) => _DailyRow(
                forecast: f,
                convertTemp: convertTemp,
                tempSymbol: tempSymbol,
              )),
        ],
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  final ForecastModel forecast;
  final double Function(double) convertTemp;
  final String tempSymbol;

  const _DailyRow({
    required this.forecast,
    required this.convertTemp,
    required this.tempSymbol,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              DateFormatter.formatDayShort(forecast.dateTime).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          CachedNetworkImage(
            imageUrl:
                'https://openweathermap.org/img/wn/${forecast.icon}@2x.png',
            height: 36,
            width: 36,
            errorWidget: (c, u, e) =>
                const Icon(Icons.cloud, color: Colors.white),
          ),
          if (forecast.pop != null && forecast.pop! > 0)
            Text(
              '${(forecast.pop! * 100).round()}%',
              style: const TextStyle(color: Colors.lightBlueAccent, fontSize: 13),
            )
          else
            const SizedBox(width: 30),
          Text(
            '${convertTemp(forecast.tempMin).round()}$tempSymbol',
            style: const TextStyle(color: Colors.white60, fontSize: 15),
          ),
          const SizedBox(width: 8),
          Text(
            '${convertTemp(forecast.tempMax).round()}$tempSymbol',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
