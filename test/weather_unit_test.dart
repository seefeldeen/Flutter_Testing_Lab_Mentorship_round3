import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/widgets/weather_display.dart';

void main() {

  test('Celsius to Fahrenheit conversion works', () {
    expect(WeatherHelper.celsiusToFahrenheit(0), 32);
    expect(WeatherHelper.celsiusToFahrenheit(100), 212);
    expect(WeatherHelper.celsiusToFahrenheit(-40), -40);
  });

  test('Fahrenheit to Celsius conversion works', () {
    expect(WeatherHelper.fahrenheitToCelsius(32), 0);
    expect(WeatherHelper.fahrenheitToCelsius(212), 100);
    expect(WeatherHelper.fahrenheitToCelsius(-40), -40);
  });

  test('fetchWeatherData returns valid data for valid city', () async {
    final data = await WeatherHelper.fetchWeatherData('New York');
    expect(data, isNotNull);
    expect(data!['city'], 'New York');
    expect(data.containsKey('temperature'), true);
  });

  test('fetchWeatherData returns null for Invalid City', () async {
    final data = await WeatherHelper.fetchWeatherData('Invalid City');
    expect(data, null);
  });

  test('WeatherData.fromJson handles null safely', () {
    expect(() => WeatherData.fromJson(null), throwsException);
  });

  test('WeatherData.fromJson fills missing fields with defaults', () {
    final json = {'city': 'Test', 'temperature': 25.0};
    final weather = WeatherData.fromJson(json);
    expect(weather.city, 'Test');
    expect(weather.temperatureCelsius, 25.0);
    expect(weather.description, 'No description');
    expect(weather.humidity, 0);
    expect(weather.windSpeed, 0.0);
    expect(weather.icon, '❓');
  });
}
