// lib/services/weather_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import 'package:weather_app/secrets.dart';


class WeatherService {
  static const _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';
  final String _apiKey = WEATHER_API_KEY; // <-- MAKE SURE YOUR KEY IS HERE

  // --- NO CHANGE TO THIS METHOD ---
  Future<WeatherModel> getWeather(String cityName) async {
    final Uri uri = Uri.parse('$_baseUrl?q=$cityName&appid=$_apiKey&units=metric');
    return _fetchWeatherFromUri(uri);
  }

  // --- ADD THIS NEW METHOD ---
  // It builds the API URL using latitude and longitude instead of city name.
  Future<WeatherModel> getWeatherByLocation(double lat, double lon) async {
    final Uri uri = Uri.parse('$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric');
    return _fetchWeatherFromUri(uri);
  }

  // --- ADD THIS NEW HELPER METHOD ---
  // We created this to avoid duplicating the http.get and error handling logic
  // in both of the methods above.
  Future<WeatherModel> _fetchWeatherFromUri(Uri uri) async {
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return WeatherModel.fromJson(json);
      } else {
        final errorJson = jsonDecode(response.body);
        //?? null-coalescing operator when left side not exist it uses right side
        final errorMessage = errorJson['message'] ?? 'Failed to load weather data.';
        throw Exception('Error: ${errorMessage} (Status code: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Failed to connect to the weather service. Please check your internet connection.');
    }
  }
}