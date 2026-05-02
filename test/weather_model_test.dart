// test/weather_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/models/forecast_model.dart';

void main() {
  group('WeatherModel Tests', () {
    final sampleJson = {
      'name': 'Ho Chi Minh City',
      'sys': {'country': 'VN', 'sunrise': 1700000000, 'sunset': 1700043600},
      'main': {
        'temp': 32.5,
        'feels_like': 38.0,
        'humidity': 75,
        'pressure': 1010,
        'temp_min': 28.0,
        'temp_max': 35.0,
      },
      'wind': {'speed': 3.5, 'deg': 180.0},
      'weather': [
        {'description': 'broken clouds', 'icon': '04d', 'main': 'Clouds'}
      ],
      'dt': 1700000000,
      'visibility': 10000,
      'clouds': {'all': 75},
    };

    test('Parse weather JSON correctly', () {
      final weather = WeatherModel.fromJson(sampleJson);

      expect(weather.cityName, 'Ho Chi Minh City');
      expect(weather.country, 'VN');
      expect(weather.temperature, 32.5);
      expect(weather.feelsLike, 38.0);
      expect(weather.humidity, 75);
      expect(weather.windSpeed, 3.5);
      expect(weather.pressure, 1010);
      expect(weather.description, 'broken clouds');
      expect(weather.icon, '04d');
      expect(weather.mainCondition, 'Clouds');
      expect(weather.tempMin, 28.0);
      expect(weather.tempMax, 35.0);
      expect(weather.visibility, 10000);
      expect(weather.cloudiness, 75);
    });

    test('WeatherModel toJson and back fromJson', () {
      final original = WeatherModel.fromJson(sampleJson);
      final json = original.toJson();
      final restored = WeatherModel.fromJson(json);

      expect(restored.cityName, original.cityName);
      expect(restored.temperature, original.temperature);
      expect(restored.humidity, original.humidity);
      expect(restored.description, original.description);
    });

    test('DateTime parsed correctly from Unix timestamp', () {
      final weather = WeatherModel.fromJson(sampleJson);
      final expectedDt =
          DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000);
      expect(weather.dateTime, expectedDt);
    });

    test('Optional fields default to null when missing', () {
      final minimalJson = {
        'name': 'TestCity',
        'sys': {'country': 'US'},
        'main': {
          'temp': 20.0,
          'feels_like': 18.0,
          'humidity': 60,
          'pressure': 1013,
        },
        'wind': {'speed': 2.0},
        'weather': [
          {'description': 'clear sky', 'icon': '01d', 'main': 'Clear'}
        ],
        'dt': 1700000000,
      };

      final weather = WeatherModel.fromJson(minimalJson);
      expect(weather.visibility, isNull);
      expect(weather.cloudiness, isNull);
      expect(weather.sunrise, isNull);
      expect(weather.sunset, isNull);
    });
  });

  group('ForecastModel Tests', () {
    final forecastJson = {
      'dt': 1700010000,
      'main': {
        'temp': 30.0,
        'temp_min': 26.0,
        'temp_max': 33.0,
        'humidity': 70,
      },
      'weather': [
        {'description': 'light rain', 'icon': '10d', 'main': 'Rain'}
      ],
      'wind': {'speed': 4.0},
      'pop': 0.6,
    };

    test('Parse forecast JSON correctly', () {
      final forecast = ForecastModel.fromJson(forecastJson);

      expect(forecast.temperature, 30.0);
      expect(forecast.tempMin, 26.0);
      expect(forecast.tempMax, 33.0);
      expect(forecast.humidity, 70);
      expect(forecast.windSpeed, 4.0);
      expect(forecast.description, 'light rain');
      expect(forecast.icon, '10d');
      expect(forecast.mainCondition, 'Rain');
      expect(forecast.pop, 0.6);
    });

    test('Precipitation probability (pop) is optional', () {
      final noPopJson = Map<String, dynamic>.from(forecastJson)
        ..remove('pop');
      final forecast = ForecastModel.fromJson(noPopJson);
      expect(forecast.pop, isNull);
    });
  });

  group('Temperature Conversion Tests', () {
    test('Celsius to Fahrenheit conversion', () {
      double celsiusToFahrenheit(double c) => c * 9 / 5 + 32;

      expect(celsiusToFahrenheit(0), 32.0);
      expect(celsiusToFahrenheit(100), 212.0);
      expect(celsiusToFahrenheit(37), closeTo(98.6, 0.1));
    });

    test('Fahrenheit stays same when unit is Celsius', () {
      double convertTemp(double celsius, String unit) {
        if (unit == 'F') return celsius * 9 / 5 + 32;
        return celsius;
      }

      expect(convertTemp(25, 'C'), 25.0);
      expect(convertTemp(25, 'F'), 77.0);
    });
  });
}
