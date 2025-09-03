import 'dart:convert';
import 'package:http/http.dart' as http;

// Weather data model
class Weather {
  final String locationName;
  final double temperature;
  final int humidity;
  final String description;
  final double windSpeed;

  Weather({
    required this.locationName,
    required this.temperature,
    required this.humidity,
    required this.description,
    required this.windSpeed,
  });

  // Factory constructor to create a Weather object from JSON
  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      locationName: json['name'] ?? 'Unknown Location',
      temperature: json['main']?['temp']?.toDouble() ?? 0.0,
      humidity: json['main']?['humidity'] ?? 0,
      description: (json['weather'] != null && json['weather'].isNotEmpty)
          ? json['weather'][0]['description']
          : 'No description',
      windSpeed: json['wind']?['speed']?.toDouble() ?? 0.0,
    );
  }
}

// Weather Service class
class WeatherService {
  final String apiKey = 'f4c8b9a6d2e1f3a7b8c9d0e1f2a3b4c5'; // Replace with your actual API key

  Future<Weather> fetchWeatherByLocation(double lat, double lon) async {
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Weather.fromJson(data);
      } else {
        return _getMockWeather();
      }
    } catch (e) {
      return _getMockWeather();
    }
  }

  // Mock data as a Weather object
  Weather _getMockWeather() {
    return Weather(
      locationName: 'Your Location',
      temperature: 26.0,
      humidity: 68,
      description: 'clear sky',
      windSpeed: 3.8,
    );
  }
}
