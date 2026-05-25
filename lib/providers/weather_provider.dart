/// Weather state provider with all-cities support
library;

import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _currentWeather;
  List<ForecastDay> _forecast = [];
  List<WeatherModel> _allCitiesWeather = [];
  bool _isLoading = false;
  bool _isLoadingAll = false;
  String? _errorMessage;
  String _currentCity = 'Delhi';

  // Getters
  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastDay> get forecast => _forecast;
  List<WeatherModel> get allCitiesWeather => _allCitiesWeather;
  bool get isLoading => _isLoading;
  bool get isLoadingAll => _isLoadingAll;
  String? get errorMessage => _errorMessage;
  String get currentCity => _currentCity;

  /// Fetch weather for a single city
  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    _errorMessage = null;
    _currentCity = city;
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getCurrentWeather(city);

      // Also fetch forecast
      final coords = WeatherService.cityCoords[city];
      if (coords != null) {
        _forecast = await _weatherService.get7DayForecast(
          coords['lat']!,
          coords['lon']!,
        );
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to fetch weather: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch weather for ALL 15 Indian cities
  Future<void> fetchAllCitiesWeather() async {
    if (_isLoadingAll) return;

    _isLoadingAll = true;
    _errorMessage = null;
    _allCitiesWeather = [];
    notifyListeners();

    try {
      for (final city in WeatherService.allCities) {
        try {
          final weather = await _weatherService.getCurrentWeather(city);
          _allCitiesWeather = [..._allCitiesWeather, weather];
          notifyListeners();
          // Small delay to avoid rate limiting
          await Future.delayed(const Duration(milliseconds: 150));
        } catch (e) {
          debugPrint('Failed to fetch weather for $city: $e');
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch weather data.';
    } finally {
      _isLoadingAll = false;
      notifyListeners();
    }
  }

  /// Fetch weather by coordinates
  Future<void> fetchWeatherByCoords(double lat, double lon) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getCurrentWeatherByCoords(
          lat, lon);
      _forecast = await _weatherService.get7DayForecast(lat, lon);
      _currentCity = _currentWeather?.cityName ?? 'Unknown';
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to fetch weather data.';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get farming suggestions based on current weather
  List<String> get farmingSuggestions {
    if (_currentWeather == null) return [];
    return WeatherService.getFarmingSuggestions(_currentWeather!);
  }
}
