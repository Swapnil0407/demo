/// Weather API service using Open-Meteo (free, no API key, CORS-friendly)
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const String _geocodeUrl =
      'https://geocoding-api.open-meteo.com/v1/search';

  /// Hardcoded coordinates for 15 Indian cities
  static const Map<String, Map<String, double>> cityCoords = {
    'Delhi': {'lat': 28.6139, 'lon': 77.2090},
    'Mumbai': {'lat': 19.0760, 'lon': 72.8777},
    'Bangalore': {'lat': 12.9716, 'lon': 77.5946},
    'Chennai': {'lat': 13.0827, 'lon': 80.2707},
    'Kolkata': {'lat': 22.5726, 'lon': 88.3639},
    'Hyderabad': {'lat': 17.3850, 'lon': 78.4867},
    'Jaipur': {'lat': 26.9124, 'lon': 75.7873},
    'Pune': {'lat': 18.5204, 'lon': 73.8567},
    'Ahmedabad': {'lat': 23.0225, 'lon': 72.5714},
    'Lucknow': {'lat': 26.8467, 'lon': 80.9462},
    'Chandigarh': {'lat': 30.7333, 'lon': 76.7794},
    'Bhopal': {'lat': 23.2599, 'lon': 77.4126},
    'Nagpur': {'lat': 21.1458, 'lon': 79.0882},
    'Varanasi': {'lat': 25.3176, 'lon': 83.0068},
    'Patna': {'lat': 25.6093, 'lon': 85.1376},
  };

  /// Get list of all city names
  static List<String> get allCities => cityCoords.keys.toList();

  /// Fetch current weather for a city
  Future<WeatherModel> getCurrentWeather(String city) async {
    final coords = cityCoords[city];
    double lat, lon;

    if (coords != null) {
      lat = coords['lat']!;
      lon = coords['lon']!;
    } else {
      final location = await searchCity(city);
      if (location != null) {
        lat = location['lat']!;
        lon = location['lon']!;
      } else {
        throw Exception('City not found: $city');
      }
    }

    return getCurrentWeatherByCoords(lat, lon, cityName: city);
  }

  /// Fetch current weather by coordinates
  Future<WeatherModel> getCurrentWeatherByCoords(double lat, double lon,
      {String cityName = 'Unknown'}) async {
    final url = Uri.parse(
      '$_baseUrl?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
      'weather_code,wind_speed_10m,surface_pressure'
      '&timezone=auto',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return WeatherModel.fromOpenMeteo(data, cityName);
    } else {
      throw Exception('Failed to load weather: ${response.statusCode}');
    }
  }

  /// Fetch 7-day forecast
  Future<List<ForecastDay>> get7DayForecast(double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl?latitude=$lat&longitude=$lon'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min,'
      'precipitation_probability_max'
      '&timezone=auto&forecast_days=7',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final daily = data['daily'] as Map<String, dynamic>;
      final days = (daily['time'] as List).length;

      return List.generate(
          days, (i) => ForecastDay.fromOpenMeteo(daily, i));
    } else {
      return [];
    }
  }

  /// Search city using Open-Meteo geocoding
  Future<Map<String, double>?> searchCity(String query) async {
    final url = Uri.parse('$_geocodeUrl?name=$query&count=1&language=en');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List?;
      if (results != null && results.isNotEmpty) {
        return {
          'lat': (results[0]['latitude'] as num).toDouble(),
          'lon': (results[0]['longitude'] as num).toDouble(),
        };
      }
    }
    return null;
  }

  /// Get farming suggestions based on weather conditions
  static List<String> getFarmingSuggestions(WeatherModel weather) {
    final suggestions = <String>[];
    final temp = weather.temperature;
    final humidity = weather.humidity;

    suggestions.add(weather.farmingSuggestion);

    if (temp > 30 && humidity < 40) {
      suggestions.add(
          ' Low moisture detected. Consider drip irrigation to conserve water.');
    }
    if (humidity > 70) {
      suggestions.add(
          ' High humidity alert. Monitor for fungal infections on crops.');
    }
    if (temp >= 20 && temp <= 30) {
      suggestions
          .add(' Ideal temperature for planting most vegetable crops.');
    }
    if (temp < 15) {
      suggestions.add(
          ' Frost risk! Cover tender seedlings and use mulch for protection.');
    }

    return suggestions;
  }
}
