import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Weather service for fetching current weather data
/// Uses OpenWeatherMap API
class WeatherService {
  WeatherService._();
  static final WeatherService instance = WeatherService._();

  String? _apiKey;
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  /// Initialize the weather service with API key
  void initialize(String apiKey) {
    _apiKey = apiKey;
  }

  /// Check if service is initialized
  bool get isInitialized => _apiKey != null && _apiKey!.isNotEmpty;

  /// Get current weather by coordinates
  Future<WeatherData?> getCurrentWeather(double lat, double lon) async {
    if (!isInitialized) {
      debugPrint('WeatherService: API key not set');
      return null;
    }

    try {
      final url = Uri.parse(
        '$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data);
      } else {
        debugPrint('WeatherService: API error ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('WeatherService: Error fetching weather: $e');
      return null;
    }
  }

  /// Get weather by city name
  Future<WeatherData?> getWeatherByCity(String city) async {
    if (!isInitialized) {
      debugPrint('WeatherService: API key not set');
      return null;
    }

    try {
      final url = Uri.parse(
        '$_baseUrl?q=$city&appid=$_apiKey&units=metric',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data);
      } else {
        debugPrint('WeatherService: API error ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('WeatherService: Error fetching weather: $e');
      return null;
    }
  }
}

/// Weather data model
class WeatherData {
  final String condition;
  final String description;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String icon;
  final String cityName;
  final DateTime timestamp;

  const WeatherData({
    required this.condition,
    required this.description,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
    required this.cityName,
    required this.timestamp,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'] as List;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;

    return WeatherData(
      condition: weather.isNotEmpty ? weather[0]['main'] as String : 'Unknown',
      description: weather.isNotEmpty ? weather[0]['description'] as String : '',
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: main['humidity'] as int,
      windSpeed: (wind['speed'] as num).toDouble(),
      icon: weather.isNotEmpty ? weather[0]['icon'] as String : '01d',
      cityName: json['name'] as String? ?? '',
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'condition': condition,
      'description': description,
      'temperature': temperature,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'icon': icon,
      'cityName': cityName,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Get weather icon URL
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';

  /// Get emoji representation of weather
  String get emoji {
    switch (condition.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
      case 'drizzle':
        return '🌧️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
      case 'haze':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  /// Get formatted temperature string
  String get temperatureString => '${temperature.round()}°C';

  /// Get formatted string for display
  String get displayString => '$emoji $temperatureString';

  /// Get detailed display string
  String get detailedString => '$emoji ${condition.capitalize()} • $temperatureString';
}

/// Extension for string capitalization
extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
