import 'package:flutter/material.dart';

class WeatherDisplay extends StatefulWidget {
  const WeatherDisplay({super.key});

  @override
  State<WeatherDisplay> createState() => _WeatherDisplayState();
}

class _WeatherDisplayState extends State<WeatherDisplay> {
  WeatherData? _weatherData;
  bool _isLoading = false;
  String? _error;
  bool _useFahrenheit = false;
  String _selectedCity = 'New York';

  final List<String> _cities = ['New York', 'London', 'Tokyo', 'Invalid City'];

  Future<void> _loadWeather() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await WeatherHelper.fetchWeatherData(_selectedCity);

      if (data == null) {
        throw Exception('No data returned from API');
      }

      final parsed = WeatherData.fromJson(data);

      if (!mounted) return;
      setState(() {
        _weatherData = parsed;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _weatherData = null;
        _isLoading = false;
        _error = 'Failed to load weather: ${e.toString()}';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadWeather());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('weatherDisplay'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // City selection + Refresh
          Row(
            children: [
              const Text('City: '),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButton<String>(
                  key: const Key('cityDropdown'),
                  value: _selectedCity,
                  isExpanded: true,
                  items: _cities
                      .map((city) =>
                      DropdownMenuItem(value: city, child: Text(city)))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedCity = value;
                    });
                    _loadWeather();
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                key: const Key('refreshButton'),
                onPressed: _loadWeather,
                child: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Unit toggle
          Row(
            children: [
              const Text('Temperature Unit:'),
              const SizedBox(width: 10),
              Switch(
                key: const Key('unitSwitch'),
                value: _useFahrenheit,
                onChanged: (value) {
                  setState(() {
                    _useFahrenheit = value;
                  });
                },
              ),
              Text(_useFahrenheit ? 'Fahrenheit' : 'Celsius'),
            ],
          ),
          const SizedBox(height: 16),

          // Body: loading, error, or weather
          if (_isLoading && _error == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: CircularProgressIndicator(key: Key('loadingIndicator')),
              ),
            )
          else if (_error != null)
            Center(
              child: Column(
                key: const Key('errorView'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _error!,
                    style: const TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    key: const Key('retryButton'),
                    onPressed: _loadWeather,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (_weatherData != null)
              Card(
                key: const Key('weatherCard'),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // header
                      Row(
                        children: [
                          Text(
                            _weatherData!.icon,
                            style: const TextStyle(fontSize: 48),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _weatherData!.city,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _weatherData!.description,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // temperature center
                      Center(
                        child: Text(
                          _useFahrenheit
                              ? '${WeatherHelper.celsiusToFahrenheit(_weatherData!.temperatureCelsius).toStringAsFixed(1)}°F'
                              : '${_weatherData!.temperatureCelsius.toStringAsFixed(1)}°C',
                          key: const Key('temperatureText'),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // details
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildWeatherDetail(
                            'Humidity',
                            '${_weatherData!.humidity}%',
                            Icons.water_drop,
                            key: const Key('humidityDetail'),
                          ),
                          _buildWeatherDetail(
                            'Wind Speed',
                            '${_weatherData!.windSpeed} km/h',
                            Icons.air,
                            key: const Key('windDetail'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildWeatherDetail(String label, String value, IconData icon,
      {Key? key}) {
    return Column(
      key: key,
      children: [
        Icon(icon, color: Colors.blue, size: 32),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}


class WeatherData {
  final String city;
  final double temperatureCelsius;
  final String description;
  final int humidity;
  final double windSpeed;
  final String icon;

  WeatherData({
    required this.city,
    required this.temperatureCelsius,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
  });

  /// Factory that is robust to null/malformed input
  factory WeatherData.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      throw Exception('Weather JSON is null');
    }

    // Temperature may be int or double; handle both safely
    final tempRaw = json['temperature'];
    final double temp = _toDoubleSafe(tempRaw, fallback: 0.0);

    return WeatherData(
      city: (json['city'] as String?) ?? 'Unknown',
      temperatureCelsius: temp,
      description: (json['description'] as String?) ?? 'No description',
      humidity: (json['humidity'] is int)
          ? (json['humidity'] as int)
          : (json['humidity'] is String)
          ? int.tryParse(json['humidity'] as String) ?? 0
          : 0,
      windSpeed: _toDoubleSafe(json['windSpeed'], fallback: 0.0),
      icon: (json['icon'] as String?) ?? '❓',
    );
  }

  static double _toDoubleSafe(dynamic value, {required double fallback}) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? fallback;
    }
    return fallback;
  }
}



class WeatherHelper {
  /// Correct Celsius -> Fahrenheit
  static double celsiusToFahrenheit(double celsius) => (celsius * 9 / 5) + 32;

  /// Correct Fahrenheit -> Celsius
  static double fahrenheitToCelsius(double fahrenheit) =>
      (fahrenheit - 32) * 5 / 9;

  /// Simulate API call that sometimes returns null or malformed data
  static Future<Map<String, dynamic>?> fetchWeatherData(String city) async {
    await Future.delayed(const Duration(seconds:2 )); // shorter delay

    if (city == 'Invalid City') return null;

    final now = DateTime.now().millisecond;
    if (now % 7 == 0) {
      return {'city': city, 'temperature': 22.5}; // minimal data
    }

    return {
      'city': city,
      'temperature': city == 'London' ? 15.0 : (city == 'Tokyo' ? 25.0 : 22.5),
      'description': city == 'London'
          ? 'Rainy'
          : (city == 'Tokyo' ? 'Cloudy' : 'Sunny'),
      'humidity': city == 'London' ? 85 : (city == 'Tokyo' ? 70 : 65),
      'windSpeed': city == 'London' ? 8.5 : (city == 'Tokyo' ? 5.2 : 12.3),
      'icon': city == 'London' ? '🌧️' : (city == 'Tokyo' ? '☁️' : '☀️'),
    };
  }
}

