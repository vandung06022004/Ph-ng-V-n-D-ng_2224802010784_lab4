// lib/providers/weather_provider.dart

import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

enum WeatherState { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService;
  final LocationService _locationService;
  final StorageService _storageService;

  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  WeatherState _state = WeatherState.initial;
  String _errorMessage = '';
  bool _isFromCache = false;
  DateTime? _lastUpdate;
  String _tempUnit = 'C'; // C or F
  bool _is24h = true;

  WeatherProvider(
    this._weatherService,
    this._locationService,
    this._storageService,
  ) {
    _loadSettings();
  }

  // Getters
  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  WeatherState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isFromCache => _isFromCache;
  DateTime? get lastUpdate => _lastUpdate;
  String get tempUnit => _tempUnit;
  bool get is24h => _is24h;

  // Convert temperature based on unit
  double convertTemp(double celsius) {
    if (_tempUnit == 'F') return celsius * 9 / 5 + 32;
    return celsius;
  }

  String get tempSymbol => _tempUnit == 'F' ? '°F' : '°C';

  Future<void> _loadSettings() async {
    _tempUnit = await _storageService.getTempUnit();
    _is24h = await _storageService.getTimeFormat();
    notifyListeners();
  }

  // Fetch weather by city
  Future<void> fetchWeatherByCity(String cityName) async {
    _state = WeatherState.loading;
    _isFromCache = false;
    notifyListeners();

    try {
      _currentWeather =
          await _weatherService.getCurrentWeatherByCity(cityName);
      _forecast = await _weatherService.getForecast(cityName);
      await _storageService.saveWeatherData(_currentWeather!);
      await _storageService.addRecentSearch(cityName);

      _lastUpdate = DateTime.now();
      _state = WeatherState.loaded;
      _errorMessage = '';
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }

  // Fetch weather by current location
  Future<void> fetchWeatherByLocation() async {
    _state = WeatherState.loading;
    _isFromCache = false;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentLocation();
      _currentWeather = await _weatherService.getCurrentWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      _forecast = await _weatherService.getForecastByCoordinates(
        position.latitude,
        position.longitude,
      );
      await _storageService.saveWeatherData(_currentWeather!);

      _lastUpdate = DateTime.now();
      _state = WeatherState.loaded;
      _errorMessage = '';
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      print('========= LỖI CHI TIẾT =========');
      print(e.toString());
      print('================================');
      // Try to load cached data
      await loadCachedWeather();
    }

    notifyListeners();
  }

  // Load cached weather
  Future<void> loadCachedWeather() async {
    final cachedWeather = await _storageService.getCachedWeather();
    if (cachedWeather != null) {
      _currentWeather = cachedWeather;
      _isFromCache = true;
      _lastUpdate = await _storageService.getLastUpdateTime();
      _state = WeatherState.loaded;
      notifyListeners();
    }
  }

  // Refresh weather data
  Future<void> refreshWeather() async {
    if (_currentWeather != null) {
      await fetchWeatherByCity(_currentWeather!.cityName);
    } else {
      await fetchWeatherByLocation();
    }
  }

  // Settings
  Future<void> setTempUnit(String unit) async {
    _tempUnit = unit;
    await _storageService.saveTempUnit(unit);
    notifyListeners();
  }

  Future<void> setTimeFormat(bool is24h) async {
    _is24h = is24h;
    await _storageService.saveTimeFormat(is24h);
    notifyListeners();
  }

  // Forecast helpers
  List<ForecastModel> get hourlyForecast {
    final now = DateTime.now();
    return _forecast.where((f) => f.dateTime.isAfter(now)).take(8).toList();
  }

  List<ForecastModel> get dailyForecast {
    final Map<String, ForecastModel> dailyMap = {};
    for (var f in _forecast) {
      final key =
          '${f.dateTime.year}-${f.dateTime.month}-${f.dateTime.day}';
      if (!dailyMap.containsKey(key)) {
        dailyMap[key] = f;
      }
    }
    return dailyMap.values.take(5).toList();
  }
}
