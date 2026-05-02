// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';
import '../utils/date_formatter.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/daily_forecast_card.dart';
import '../widgets/weather_detail_item.dart';
import '../widgets/loading_shimmer.dart';
import '../widgets/error_widget.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().fetchWeatherByLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {
          if (provider.state == WeatherState.loading) {
            return const LoadingShimmer();
          }

          if (provider.state == WeatherState.error &&
              provider.currentWeather == null) {
            return ErrorWidgetCustom(
              message: provider.errorMessage,
              onRetry: () => provider.fetchWeatherByLocation(),
            );
          }

          if (provider.currentWeather == null) {
            return _buildEmptyState(provider);
          }

          final weather = provider.currentWeather!;
          final isNight =
              DateFormatter.isNight(weather.sunrise, weather.sunset);
          final gradient =
              AppColors.getGradient(weather.mainCondition, isNight: isNight);

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: RefreshIndicator(
              onRefresh: () => provider.refreshWeather(),
              color: Colors.white,
              backgroundColor: Colors.transparent,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Cache indicator
                        if (provider.isFromCache)
                          _buildCacheBanner(provider),

                        // Current weather card
                        CurrentWeatherCard(
                          weather: weather,
                          convertTemp: provider.convertTemp,
                          tempSymbol: provider.tempSymbol,
                        ),

                        // Hourly forecast
                        HourlyForecastList(
                          forecasts: provider.hourlyForecast,
                          convertTemp: provider.convertTemp,
                          tempSymbol: provider.tempSymbol,
                          is24h: provider.is24h,
                        ),

                        // Daily forecast
                        DailyForecastCard(
                          forecasts: provider.dailyForecast,
                          convertTemp: provider.convertTemp,
                          tempSymbol: provider.tempSymbol,
                        ),

                        // Weather details
                        _buildWeatherDetails(provider),

                        // Sunrise/Sunset
                        if (weather.sunrise != null && weather.sunset != null)
                          _buildSunriseSunset(weather),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.my_location, color: Colors.white),
        tooltip: 'Vị trí hiện tại',
        onPressed: () =>
            context.read<WeatherProvider>().fetchWeatherByLocation(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildCacheBanner(WeatherProvider provider) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 100, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.offline_bolt, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            provider.lastUpdate != null
                ? 'Dữ liệu cache từ ${_formatRelativeTime(provider.lastUpdate!)}'
                : 'Đang hiển thị dữ liệu cache',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDetails(WeatherProvider provider) {
    final weather = provider.currentWeather!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 12),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white70, size: 18),
                SizedBox(width: 6),
                Text(
                  'CHI TIẾT THỜI TIẾT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              WeatherDetailItem(
                icon: Icons.water_drop,
                label: 'Độ ẩm',
                value: '${weather.humidity}%',
                color: Colors.lightBlueAccent,
              ),
              WeatherDetailItem(
                icon: Icons.air,
                label: 'Tốc độ gió',
                value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                color: Colors.tealAccent,
              ),
              WeatherDetailItem(
                icon: Icons.compress,
                label: 'Áp suất',
                value: '${weather.pressure} hPa',
                color: Colors.purpleAccent,
              ),
              WeatherDetailItem(
                icon: Icons.visibility,
                label: 'Tầm nhìn',
                value: weather.visibility != null
                    ? '${(weather.visibility! / 1000).toStringAsFixed(1)} km'
                    : 'N/A',
                color: Colors.amberAccent,
              ),
              WeatherDetailItem(
                icon: Icons.cloud,
                label: 'Độ che phủ mây',
                value: '${weather.cloudiness ?? 0}%',
                color: Colors.white70,
              ),
              WeatherDetailItem(
                icon: Icons.thermostat,
                label: 'Cảm giác như',
                value:
                    '${provider.convertTemp(weather.feelsLike).round()}${provider.tempSymbol}',
                color: Colors.orangeAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSunriseSunset(weather) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _sunItem(
            icon: Icons.wb_sunny,
            label: 'Bình minh',
            time: DateFormatter.formatSunTime(weather.sunrise!),
            color: Colors.amberAccent,
          ),
          Container(
              height: 50,
              width: 1,
              color: Colors.white24),
          _sunItem(
            icon: Icons.nightlight_round,
            label: 'Hoàng hôn',
            time: DateFormatter.formatSunTime(weather.sunset!),
            color: Colors.deepOrangeAccent,
          ),
        ],
      ),
    );
  }

  Widget _sunItem({
    required IconData icon,
    required String label,
    required String time,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(time,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 13)),
      ],
    );
  }

  Widget _buildEmptyState(WeatherProvider provider) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wb_cloudy_outlined,
                size: 80, color: Colors.white54),
            const SizedBox(height: 20),
            const Text('Chào mừng đến Weather App!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Cho phép quyền vị trí hoặc tìm kiếm thành phố',
                style: TextStyle(color: Colors.white70, fontSize: 15),
                textAlign: TextAlign.center),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => provider.fetchWeatherByLocation(),
              icon: const Icon(Icons.my_location),
              label: const Text('Dùng vị trí hiện tại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF667EEA),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SearchScreen()),
      ),
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF667EEA),
      child: const Icon(Icons.search),
    );
  }

  String _formatRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    return '${diff.inHours} giờ trước';
  }
}
