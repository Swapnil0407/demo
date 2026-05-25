/// Weather data models (Open-Meteo API)
library;

class WeatherModel {
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final String cityName;
  final int pressure;
  final int visibility;
  final DateTime timestamp;
  final int weatherCode;

  WeatherModel({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
    required this.cityName,
    required this.pressure,
    required this.visibility,
    required this.timestamp,
    this.weatherCode = 0,
  });

  /// Create from Open-Meteo API response
  factory WeatherModel.fromOpenMeteo(
      Map<String, dynamic> json, String city) {
    final current = json['current'] ?? json['current_weather'] ?? {};
    final hourlyUnits = json['hourly'] ?? {};

    final code = current['weather_code'] ?? current['weathercode'] ?? 0;
    final temp = (current['temperature_2m'] ?? current['temperature'] ?? 0)
        .toDouble();
    final wind =
        (current['wind_speed_10m'] ?? current['windspeed'] ?? 0).toDouble();
    final humidity =
        (current['relative_humidity_2m'] ?? _getFirstHourly(hourlyUnits, 'relative_humidity_2m'))
            .toDouble();
    final pressure =
        (current['surface_pressure'] ?? _getFirstHourly(hourlyUnits, 'surface_pressure'))
            .toInt();
    final feelsLike =
        (current['apparent_temperature'] ?? temp).toDouble();

    return WeatherModel(
      temperature: temp,
      feelsLike: feelsLike,
      humidity: humidity,
      windSpeed: wind,
      description: _weatherCodeToDescription(code as int),
      icon: _weatherCodeToIcon(code),
      cityName: city,
      pressure: pressure,
      visibility: 10000,
      timestamp: DateTime.now(),
      weatherCode: code,
    );
  }

  static num _getFirstHourly(Map<String, dynamic> hourly, String key) {
    final list = hourly[key];
    if (list is List && list.isNotEmpty) return list[0] as num;
    return 0;
  }

  /// Weather code to readable description
  static String _weatherCodeToDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 49) return 'Foggy';
    if (code <= 59) return 'Drizzle';
    if (code <= 69) return 'Rain';
    if (code <= 79) return 'Snow';
    if (code <= 84) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  /// Weather code to emoji icon
  static String _weatherCodeToIcon(int code) {
    if (code == 0) return '☀️';
    if (code <= 3) return '⛅';
    if (code <= 49) return '🌫️';
    if (code <= 59) return '🌦️';
    if (code <= 69) return '🌧️';
    if (code <= 79) return '❄️';
    if (code <= 84) return '🌧️';
    if (code <= 86) return '🌨️';
    if (code <= 99) return '⛈️';
    return '🌤️';
  }

  /// Get weather emoji
  String get weatherEmoji => icon;

  /// Get city image URL (Wikipedia Commons - reliable, no CORS)
  static String getCityImage(String city) {
    final images = <String, String>{
      'Delhi':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/India_Gate_in_New_Delhi_03-2016.jpg/800px-India_Gate_in_New_Delhi_03-2016.jpg',
      'Mumbai':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/Mumbai_03-2016_30_Gateway_of_India.jpg/800px-Mumbai_03-2016_30_Gateway_of_India.jpg',
      'Bangalore':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e3/Vidhana_Soudha2.jpg/800px-Vidhana_Soudha2.jpg',
      'Chennai':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/6/61/Marina_Beach%2C_Chennai.jpg/800px-Marina_Beach%2C_Chennai.jpg',
      'Kolkata':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/33/Howrah_Bridge_Kolkata.jpg/800px-Howrah_Bridge_Kolkata.jpg',
      'Hyderabad':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/7/71/Charminar_Hyderabad_1.jpg/800px-Charminar_Hyderabad_1.jpg',
      'Jaipur':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6b/Hawa_Mahal_on_a_stormy_afternoon.jpg/800px-Hawa_Mahal_on_a_stormy_afternoon.jpg',
      'Pune':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/0/05/Shaniwarwada_gate.JPG/800px-Shaniwarwada_gate.JPG',
      'Ahmedabad':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/c/cd/Sabarmati_Ashram.jpg/800px-Sabarmati_Ashram.jpg',
      'Lucknow':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Bara_Imambara%2C_Lucknow.jpg/800px-Bara_Imambara%2C_Lucknow.jpg',
      'Chandigarh':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3c/Open_Hand_Monument_Chandigarh.jpg/800px-Open_Hand_Monument_Chandigarh.jpg',
      'Bhopal':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/30/Taj_ul_Masajid_Bhopal.jpg/800px-Taj_ul_Masajid_Bhopal.jpg',
      'Nagpur':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/3/39/Deekshabhoomi.jpg/800px-Deekshabhoomi.jpg',
      'Varanasi':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/2/20/Ahilya_Ghat_by_the_Ganges%2C_Varanasi.jpg/800px-Ahilya_Ghat_by_the_Ganges%2C_Varanasi.jpg',
      'Patna':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d7/Golghar%2C_Patna%2C_Bihar%2C_India.JPG/800px-Golghar%2C_Patna%2C_Bihar%2C_India.JPG',
    };

    return images[city] ?? 'https://picsum.photos/seed/$city/400/200';
  }

  /// Get farming suggestion based on weather
  String get farmingSuggestion {
    if (temperature > 40) {
      return 'Extreme heat! Increase irrigation frequency and apply mulch to conserve soil moisture.';
    } else if (temperature > 35) {
      return 'Hot weather. Water crops early morning or late evening to minimize evaporation.';
    } else if (temperature < 10) {
      return 'Cold weather. Protect sensitive crops with row covers or mulch.';
    } else if (humidity > 80) {
      return 'High humidity. Watch for fungal diseases and ensure good air circulation.';
    } else if (windSpeed > 20) {
      return 'Strong winds. Postpone spraying operations and check plant supports.';
    } else {
      return 'Favorable conditions for most farming activities. Good time for planting and field work.';
    }
  }
}

/// Daily forecast model (Open-Meteo)
class ForecastDay {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String description;
  final String icon;
  final double humidity;

  ForecastDay({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.icon,
    required this.humidity,
  });

  factory ForecastDay.fromOpenMeteo(Map<String, dynamic> daily, int index) {
    final code = (daily['weather_code'] as List)[index] as int;
    return ForecastDay(
      date: DateTime.parse((daily['time'] as List)[index]),
      tempMin: ((daily['temperature_2m_min'] as List)[index] as num).toDouble(),
      tempMax: ((daily['temperature_2m_max'] as List)[index] as num).toDouble(),
      description: WeatherModel._weatherCodeToDescription(code),
      icon: WeatherModel._weatherCodeToIcon(code),
      humidity: daily['precipitation_probability_max'] != null
          ? ((daily['precipitation_probability_max'] as List)[index] as num)
              .toDouble()
          : 0,
    );
  }
}
