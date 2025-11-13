import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class WeatherData {
  final String location;
  final double temperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;

  WeatherData({
    required this.location,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json, String cityName) {
    return WeatherData(
      location: cityName,
      temperature: json['main']['temp'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
    );
  }
}

class WeatherService {
  // Using OpenWeatherMap free API
  static const String _apiKey = 'a012a950090193ce966f7aa9e58a7d9f';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherData?> getCurrentWeather() async {
    try {
      // Try to get real weather data first
      try {
        // Check location permission
        final permission = await Permission.location.request();
        if (permission.isGranted) {
          // Get current position
          final position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 10),
          );

          final url = '$_baseUrl?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric';
          final response = await http.get(Uri.parse(url));

          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            return WeatherData.fromJson(data, data['name']);
          }
        }
      } catch (locationError) {
        print('Location error: $locationError');
      }
      
      // Fallback to mock data if real API fails
      return _getMockWeatherData();
    } catch (e) {
      print('Weather service error: $e');
      return _getMockWeatherData();
    }
  }

  WeatherData _getMockWeatherData() {
    // Get current time to determine appropriate weather
    final hour = DateTime.now().hour;
    final isDay = hour >= 6 && hour < 18;
    
    // Mock weather data based on time of day
    final mockWeatherOptions = [
      WeatherData(
        location: 'Mumbai',
        temperature: 26.0,
        description: isDay ? 'Partly cloudy' : 'Clear night',
        icon: isDay ? '02d' : '01n',
        humidity: 68,
        windSpeed: 3.5,
      ),
      WeatherData(
        location: 'Delhi',
        temperature: 29.0,
        description: isDay ? 'Sunny' : 'Clear night',
        icon: isDay ? '01d' : '01n',
        humidity: 52,
        windSpeed: 2.8,
      ),
      WeatherData(
        location: 'Bangalore',
        temperature: 23.0,
        description: isDay ? 'Light rain' : 'Light rain',
        icon: isDay ? '10d' : '10n',
        humidity: 85,
        windSpeed: 4.2,
      ),
    ];

    // Return weather based on current time
    final index = DateTime.now().hour % 3;
    return mockWeatherOptions[index];
  }

  String getWeatherIcon(String iconCode) {
    switch (iconCode) {
      case '01d':
      case '01n':
        return '☀️';
      case '02d':
      case '02n':
        return '⛅';
      case '03d':
      case '03n':
      case '04d':
      case '04n':
        return '☁️';
      case '09d':
      case '09n':
        return '🌧️';
      case '10d':
      case '10n':
        return '🌦️';
      case '11d':
      case '11n':
        return '⛈️';
      case '13d':
      case '13n':
        return '❄️';
      case '50d':
      case '50n':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  Future<bool> requestLocationPermission() async {
    final permission = await Permission.location.request();
    return permission.isGranted;
  }
}
