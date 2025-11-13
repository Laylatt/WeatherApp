import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Thay API_KEY bằng key của bạn
  static const String _apiKey = 'e3e4dc6bea87c91175c9c88b9569c097';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  /// Lấy weather JSON từ OpenWeatherMap bằng lat/lon.
  /// Trả về Map parsed JSON nếu thành công, hoặc ném exception nếu lỗi.
  static Future<Map<String, dynamic>> fetchWeather({
    required double lat,
    required double lon,
    String units = 'metric', // 'metric' cho độ C, 'imperial' cho Fahrenheit
    String lang = 'en',
  }) async {
    final uri = Uri.parse(
      '$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=$units&lang=$lang',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = json.decode(response.body);
      return jsonBody;
    } else {
      // Ném lỗi với body để debug
      throw Exception(
        'Lỗi khi tải weather: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
