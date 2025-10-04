import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import 'package:geolocator/geolocator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _weatherService = WeatherService();
  final _cityController = TextEditingController();

  WeatherModel? _weather;
  bool _isLoading = true;
  String? _errorMessage;
  String _weatherCondition = 'default';

  @override
  void initState() {
    super.initState();
    // Fetch initial weather for a default city
    _fetchWeatherForCurrentUserLocation();
  }
  // ADD THIS ENTIRE NEW METHOD
Future<void> _fetchWeatherForCurrentUserLocation() async {
  // We don't need to set loading=true here because we already did it
  // when the state was initialized.

  try {
    // 1. Check for location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // 2. If denied, throw an error to be displayed to the user
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
       throw Exception("Location permissions are denied. Please enable them in app settings or search for a city.");
    }
    
    // 3. Get the device's current GPS coordinates
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low, // Lower accuracy is faster
    );
    
    // 4. Use our new service method to fetch weather with those coordinates
    final weather = await _weatherService.getWeatherByLocation(position.latitude, position.longitude);
    
    // 5. Update the UI with the fetched weather
    setState(() {
      _weather = weather;
      _updateBackground(weather.description);
    });

  } catch (e) {
    // If anything goes wrong, show the error message
    setState(() {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    });
  } finally {
     // 6. No matter what, stop loading
     setState(() {
      _isLoading = false;
    });
  }
}

  // Main function to fetch weather data from the service
  Future<void> _fetchWeather([String? cityName]) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final city = cityName ?? _cityController.text;
      if (city.isEmpty) {
        throw Exception("Please enter a city name.");
      }
      final weather = await _weatherService.getWeather(city);
      setState(() {
        _weather = weather;
        _updateBackground(weather.description);
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _weather = null; // Clear previous weather data on error
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Updates the background gradient based on the weather description
  void _updateBackground(String description) {
    if (description.contains('clear')) {
      _weatherCondition = 'clear';
    } else if (description.contains('rain') || description.contains('drizzle')) {
      _weatherCondition = 'rain';
    } else if (description.contains('cloud')) {
      _weatherCondition = 'clouds';
    } else if (description.contains('snow')) {
      _weatherCondition = 'snow';
    } else if (description.contains('thunderstorm')) {
      _weatherCondition = 'thunderstorm';
    } else {
      _weatherCondition = 'default';
    }
  }

  // Returns a decoration based on the current weather condition for the animation
  BoxDecoration _getWeatherBackground() {
    switch (_weatherCondition) {
      case 'clear':
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF47B5FF), Color(0xFF1363DF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
      case 'clouds':
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6E85B7), Color(0xFF4D455D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
      case 'rain':
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2C3E50), Color(0xFF4B778D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
       case 'thunderstorm':
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E2E), Color(0xFF2C3E50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
      case 'snow':
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFBDE0FE), Color(0xFF8EADD5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
      default:
        return const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A4E69), Color(0xFF22223B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        );
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: _getWeatherBackground(),
            curve: Curves.easeInOut,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Search Bar ---
                  _buildSearchBar(),
                  const SizedBox(height: 32),

                  // --- Content Area (Loading/Error/Weather) ---
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: Colors.white))
                        : _errorMessage != null
                            ? Center(child: Text(_errorMessage!, style: textTheme.bodyMedium?.copyWith(color: Colors.redAccent), textAlign: TextAlign.center))
                            : _weather != null
                                ? _buildWeatherDisplay(textTheme)
                                : const SizedBox(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Builds the styled search bar
  Widget _buildSearchBar() {
    return TextField(
      controller: _cityController,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Enter city name...',
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        suffixIcon: IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () {
            _fetchWeather();
            FocusScope.of(context).unfocus(); // Dismiss keyboard
          },
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white),
        ),
      ),
      onSubmitted: (_) => _fetchWeather(),
    );
  }

  // Builds the main weather display with a glassmorphism card
  Widget _buildWeatherDisplay(TextTheme textTheme) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      opacity: _weather != null ? 1.0 : 0.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_weather!.cityName, style: textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Text('${_weather!.temperature.round()}°C', style: textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text(_weather!.description, style: textTheme.bodyMedium),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.water_drop_outlined, color: Colors.white),
                    const SizedBox(width: 8),
                    Text('Humidity: ${_weather!.humidity}%', style: textTheme.bodyMedium),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
