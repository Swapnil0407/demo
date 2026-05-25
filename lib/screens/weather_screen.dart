/// Weather screen with all Indian cities grid + detail view
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _searchController = TextEditingController();
  String? _selectedCity;
  bool _isGettingLocation = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<WeatherProvider>(context, listen: false);
      if (provider.allCitiesWeather.isEmpty) {
        provider.fetchAllCitiesWeather();
      }
    });
  }

  /// Get weather for current GPS location
  Future<void> _getWeatherForCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('📍 Please enable location services'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location permissions denied'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions permanently denied'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        // Show loading message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📍 Getting weather for ${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}'),
            duration: const Duration(seconds: 2),
          ),
        );

        // Fetch weather by coordinates
        final provider = Provider.of<WeatherProvider>(context, listen: false);
        await provider.fetchWeatherByCoords(position.latitude, position.longitude);
        
        setState(() => _selectedCity = provider.currentCity);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      body: _selectedCity != null
          ? _buildCityDetail(provider)
          : _buildAllCitiesView(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isGettingLocation ? null : _getWeatherForCurrentLocation,
        icon: _isGettingLocation
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.my_location_rounded),
        label: Text(_isGettingLocation ? 'Getting...' : 'My Location'),
        backgroundColor: _isGettingLocation ? Colors.grey : Colors.blue,
      ),
    );
  }

  // --- All Cities Grid View ---
  Widget _buildAllCitiesView(WeatherProvider provider) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // App Bar
        SliverAppBar(
          expandedHeight: 120,
          floating: false,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: const Text('Weather - India'),
            background: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
            ),
          ),
        ),

        // Search Bar
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search any city...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send_rounded),
                      onPressed: () {
                        final query = _searchController.text.trim();
                        if (query.isNotEmpty) {
                          provider.fetchWeather(query);
                          setState(() => _selectedCity = query);
                        }
                      },
                    ),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      provider.fetchWeather(value.trim());
                      setState(() => _selectedCity = value.trim());
                    }
                  },
                ),
                const SizedBox(height: 12),
                // GPS Location Info Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade50, Colors.green.shade50],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: Colors.blue.shade700, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tap "My Location" button to get weather for your current GPS location',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Quick City Chips
        SliverToBoxAdapter(
          child: SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: WeatherService.allCities.take(8).map((city) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(city),
                    avatar: Text(
                      _getCityEmoji(city),
                      style: const TextStyle(fontSize: 14),
                    ),
                    onPressed: () {
                      provider.fetchWeather(city);
                      setState(() => _selectedCity = city);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // Loading
        if (provider.isLoadingAll && provider.allCitiesWeather.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading weather for all cities...'),
                ],
              ),
            ),
          )
        // Cities Grid
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                    MediaQuery.of(context).size.width > 600 ? 3 : 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index < provider.allCitiesWeather.length) {
                    final weather = provider.allCitiesWeather[index];
                    return _buildCityCard(weather, index);
                  }
                  return null;
                },
                childCount: provider.allCitiesWeather.length,
              ),
            ),
          ),

        // Loading more indicator
        if (provider.isLoadingAll && provider.allCitiesWeather.isNotEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }

  // --- City Card with Image ---
  Widget _buildCityCard(WeatherModel weather, int index) {
    final imageUrl = WeatherModel.getCityImage(weather.cityName);

    return GestureDetector(
      onTap: () {
        Provider.of<WeatherProvider>(context, listen: false)
            .fetchWeather(weather.cityName);
        setState(() => _selectedCity = weather.cityName);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // City Image
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                headers: const {
                  'User-Agent': 'AgriSmartAI/1.0 Flutter App'
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.blue.shade300,
                          Colors.green.shade300,
                        ],
                      ),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _getGradientColors(weather.weatherCode),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        weather.weatherEmoji,
                        style: const TextStyle(fontSize: 50),
                      ),
                    ),
                  );
                },
              ),

              // Dark gradient overlay for text readability
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.3),
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.2, 0.5, 1.0],
                  ),
                ),
              ),

              // Weather Info Overlay
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      weather.cityName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(blurRadius: 4, color: Colors.black54),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weather.description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11,
                        shadows: const [
                          Shadow(blurRadius: 4, color: Colors.black54),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${weather.temperature.round()}C',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black54),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.water_drop,
                                    color: Colors.lightBlueAccent, size: 13),
                                const SizedBox(width: 2),
                                Text(
                                  '${weather.humidity.round()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    shadows: [
                                      Shadow(
                                          blurRadius: 4,
                                          color: Colors.black54),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.air,
                                    color: Colors.white70, size: 13),
                                const SizedBox(width: 2),
                                Text(
                                  '${weather.windSpeed.round()} km/h',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    shadows: [
                                      Shadow(
                                          blurRadius: 4,
                                          color: Colors.black54),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Weather Emoji badge
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    weather.weatherEmoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 80).ms, duration: 400.ms).scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.0, 1.0),
          delay: (index * 80).ms,
          duration: 400.ms,
        );
  }

  // --- City Detail View ---
  Widget _buildCityDetail(WeatherProvider provider) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => setState(() => _selectedCity = null),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(_selectedCity ?? ''),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    WeatherModel.getCityImage(_selectedCity ?? ''),
                    fit: BoxFit.cover,
                    headers: const {
                      'User-Agent': 'AgriSmartAI/1.0 Flutter App'
                    },
                    errorBuilder: (_, error, stack) => Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (provider.errorMessage != null)
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.cloud_off_rounded,
                              size: 60, color: Colors.grey),
                          const SizedBox(height: 12),
                          Text(provider.errorMessage!,
                              textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () =>
                                provider.fetchWeather(_selectedCity!),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  else if (provider.currentWeather != null) ...[
                    _buildMainWeatherCard(provider.currentWeather!),
                    const SizedBox(height: 16),
                    _buildDetailsRow(provider.currentWeather!),
                    const SizedBox(height: 20),
                    if (provider.forecast.isNotEmpty) ...[
                      Text('7-Day Forecast',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 140,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.forecast.length,
                          itemBuilder: (context, i) =>
                              _buildForecastCard(provider.forecast[i]),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    Text('Farming Suggestions',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                    ...provider.farmingSuggestions.map((s) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color ??
                                Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryGreen
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                    Icons.tips_and_updates_rounded,
                                    color: AppTheme.primaryGreen,
                                    size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Text(s,
                                      style: const TextStyle(
                                          fontSize: 13, height: 1.4))),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainWeatherCard(WeatherModel weather) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(weather.cityName,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                weather.weatherEmoji,
                style: const TextStyle(fontSize: 50),
              ),
              const SizedBox(width: 16),
              Text(
                '${weather.temperature.round()}C',
                style: const TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              weather.description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Feels like ${weather.feelsLike.round()}C',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildDetailsRow(WeatherModel weather) {
    return Row(
      children: [
        _buildDetailChip(Icons.water_drop_rounded, Colors.blue,
            '${weather.humidity.round()}%', 'Humidity'),
        const SizedBox(width: 8),
        _buildDetailChip(Icons.air_rounded, Colors.teal,
            '${weather.windSpeed.round()} km/h', 'Wind'),
        const SizedBox(width: 8),
        _buildDetailChip(Icons.compress_rounded, Colors.purple,
            '${weather.pressure} hPa', 'Pressure'),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 500.ms);
  }

  Widget _buildDetailChip(
      IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastCard(ForecastDay day) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(weekdays[day.date.weekday - 1],
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Text(day.icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(
            '${day.tempMax.round()}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          Text(
            '${day.tempMin.round()}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // --- Helpers ---
  List<Color> _getGradientColors(int weatherCode) {
    if (weatherCode == 0) return [Colors.orange.shade300, Colors.yellow.shade300];
    if (weatherCode <= 3) {
      return [Colors.blue.shade300, Colors.lightBlue.shade200];
    }
    if (weatherCode <= 49) return [Colors.grey.shade400, Colors.grey.shade300];
    if (weatherCode <= 69) return [Colors.blue.shade400, Colors.blue.shade300];
    if (weatherCode <= 79) {
      return [Colors.blueGrey.shade300, Colors.white70];
    }
    if (weatherCode <= 99) {
      return [Colors.deepPurple.shade400, Colors.purple.shade300];
    }
    return [Colors.blue.shade300, Colors.green.shade300];
  }

  String _getCityEmoji(String city) {
    final emojis = {
      'Delhi': '',
      'Mumbai': '',
      'Bangalore': '',
      'Chennai': '',
      'Kolkata': '',
      'Hyderabad': '',
      'Jaipur': '',
      'Pune': '',
    };
    return emojis[city] ?? '';
  }
}
