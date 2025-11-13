import 'package:flutter/material.dart';
import 'location_service.dart';
import 'weather_service.dart';
import 'package:geolocator/geolocator.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _loadWeather();
  }

  Future<Map<String, dynamic>> _loadWeather() async {
    // Lấy vị trí
    Position pos = await LocationService.determinePosition();
    // Gọi API
    final data = await WeatherService.fetchWeather(
      lat: pos.latitude,
      lon: pos.longitude,
      units: 'metric',
      lang: 'en',
    );
    return data;
  }

  void _refresh() {
    setState(() {
      _weatherFuture = _loadWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _weatherFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            // Hiện lỗi rõ để người dùng biết
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Lỗi: ${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                      onPressed: _refresh,
                    ),
                  ],
                ),
              ),
            );
          }

          final weather = snapshot.data!;
          // Map structure của OpenWeatherMap
          final main = weather['main'] as Map<String, dynamic>?;
          final weatherList = weather['weather'] as List<dynamic>?;
          final sys = weather['sys'] as Map<String, dynamic>?;
          final wind = weather['wind'] as Map<String, dynamic>?;

          final double temp = main?['temp']?.toDouble() ?? 0.0;
          final int humidity = main?['humidity']?.toInt() ?? 0;
          final double feelsLike = main?['feels_like']?.toDouble() ?? 0.0;
          final String description =
              weatherList != null && weatherList.isNotEmpty
              ? (weatherList[0]['description'] ?? '')
              : '';
          final String iconCode = weatherList != null && weatherList.isNotEmpty
              ? (weatherList[0]['icon'] ?? '')
              : '';
          final String cityName = weather['name'] ?? '';
          final String country = sys?['country'] ?? '';
          final double windSpeed = wind?['speed']?.toDouble() ?? 0.0;

          return RefreshIndicator(
            onRefresh: () async {
              _refresh();
              // chờ một frame cho FutureBuilder cập nhật
              await Future.delayed(const Duration(milliseconds: 300));
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                Center(
                  child: Column(
                    children: [
                      Text(
                        '$cityName, $country',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (iconCode.isNotEmpty)
                        Image.network(
                          'https://openweathermap.org/img/wn/$iconCode@2x.png',
                          width: 100,
                          height: 100,
                          errorBuilder: (c, e, s) => const SizedBox.shrink(),
                        ),
                      Text(
                        '${temp.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description[0].toUpperCase() +
                            (description.length > 1
                                ? description.substring(1)
                                : ''),
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _infoRow(
                          'Feels like',
                          '${feelsLike.toStringAsFixed(1)}°C',
                        ),
                        const Divider(),
                        _infoRow('Humidity', '$humidity%'),
                        const Divider(),
                        _infoRow(
                          'Wind speed',
                          '${windSpeed.toStringAsFixed(1)} m/s',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Full raw JSON (for debug):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    weather.toString(),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
