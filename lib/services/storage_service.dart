// lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';

class StorageService {
  static const String _weatherKey = 'cached_weather';
  static const String _lastUpdateKey = 'last_update';
  static const String _favoriteCitiesKey = 'favorite_cities';
  static const String _recentSearchesKey = 'recent_searches';
  static const String _tempUnitKey = 'temp_unit';
  static const String _timeFormatKey = 'time_format';

  // Save weather data
  Future<void> saveWeatherData(WeatherModel weather) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weatherKey, json.encode(weather.toJson()));
    await prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Get cached weather data
  Future<WeatherModel?> getCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final weatherJson = prefs.getString(_weatherKey);

    if (weatherJson != null) {
      try {
        return WeatherModel.fromJson(json.decode(weatherJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Check if cache is valid (less than 30 minutes old)
  Future<bool> isCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getInt(_lastUpdateKey);

    if (lastUpdate == null) return false;

    final difference = DateTime.now().millisecondsSinceEpoch - lastUpdate;
    return difference < 30 * 60 * 1000; // 30 minutes
  }

  // Get last update time
  Future<DateTime?> getLastUpdateTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getInt(_lastUpdateKey);
    if (lastUpdate == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(lastUpdate);
  }

  // Save favorite cities (max 5)
  Future<void> saveFavoriteCities(List<String> cities) async {
    final prefs = await SharedPreferences.getInstance();
    final limited = cities.take(5).toList();
    await prefs.setStringList(_favoriteCitiesKey, limited);
  }

  Future<List<String>> getFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoriteCitiesKey) ?? [];
  }

  // Recent searches
  Future<void> addRecentSearch(String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> searches = prefs.getStringList(_recentSearchesKey) ?? [];
    searches.remove(cityName);
    searches.insert(0, cityName);
    if (searches.length > 10) searches = searches.take(10).toList();
    await prefs.setStringList(_recentSearchesKey, searches);
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentSearchesKey) ?? [];
  }

  Future<void> clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentSearchesKey);
  }

  // Settings
  Future<void> saveTempUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tempUnitKey, unit);
  }

  Future<String> getTempUnit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tempUnitKey) ?? 'C';
  }

  Future<void> saveTimeFormat(bool is24h) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_timeFormatKey, is24h);
  }

  Future<bool> getTimeFormat() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_timeFormatKey) ?? true;
  }
}
