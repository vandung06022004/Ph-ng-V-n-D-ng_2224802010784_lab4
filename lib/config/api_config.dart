// D:/weather_app_lab4_phungvandung/weather_app/lib/config/api_config.dart

class ApiConfig {
  static const String baseUrl = 'api.openweathermap.org'; // Chuyển về dạng host
  static const String apiKey = '784a3a33a6cb361d9f6900eb222699eb';

  // Endpoints
  static const String currentWeather = '/data/2.5/weather';
  static const String forecast = '/data/2.5/forecast';

  static String buildUrl(String endpoint, Map<String, dynamic> params) {
    // Sử dụng Uri.https để tự động xử lý mã hóa tham số và bảo mật
    final queryParams = Map<String, String>.from(
      params.map((k, v) => MapEntry(k, v.toString())),
    );

    queryParams['appid'] = apiKey;
    queryParams['units'] = 'metric';
    queryParams['lang'] = 'vi';

    return Uri.https(baseUrl, endpoint, queryParams).toString();
  }
}