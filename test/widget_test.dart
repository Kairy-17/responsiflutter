import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsi_flutter/models/location_model.dart';
import 'package:responsi_flutter/models/weather_model.dart';
import 'package:responsi_flutter/utils/weather_helper.dart';

void main() {
  group('Model Unit Tests', () {
    test('LocationModel deserialization test', () {
      final json = {
        'id': 1642911,
        'name': 'Jakarta',
        'latitude': -6.21462,
        'longitude': 106.84513,
        'country': 'Indonesia',
        'admin1': 'Jakarta',
        'country_code': 'ID',
      };

      final location = LocationModel.fromJson(json);

      expect(location.id, 1642911);
      expect(location.name, 'Jakarta');
      expect(location.latitude, -6.21462);
      expect(location.longitude, 106.84513);
      expect(location.country, 'Indonesia');
      expect(location.fullDisplayName, 'Jakarta, Indonesia');
    });

    test('WeatherModel and DailyForecast deserialization test', () {
      final json = {
        'current': {
          'time': '2026-11-26T16:00',
          'temperature_2m': 27.5,
          'relative_humidity_2m': 80,
          'apparent_temperature': 31.2,
          'precipitation': 1.2,
          'weather_code': 61,
          'wind_speed_10m': 5.4,
        },
        'daily': {
          'time': ['2026-11-26', '2026-11-27'],
          'weather_code': [61, 0],
          'temperature_2m_max': [32.0, 33.5],
          'temperature_2m_min': [24.0, 25.0],
          'precipitation_probability_max': [85, 20],
        },
      };

      final weather = WeatherModel.fromJson(json);

      expect(weather.temperature, 27.5);
      expect(weather.relativeHumidity, 80);
      expect(weather.apparentTemperature, 31.2);
      expect(weather.precipitation, 1.2);
      expect(weather.weatherCode, 61);
      expect(weather.windSpeed, 5.4);
      expect(weather.dailyForecasts.length, 2);

      expect(weather.dailyForecasts[0].weatherCode, 61);
      expect(weather.dailyForecasts[0].rainProbability, 85);
      expect(weather.dailyForecasts[1].tempMax, 33.5);
    });

    test('WeatherHelper WMO codes mapping test', () {
      expect(WeatherHelper.getWeatherDescription(0), 'Cerah');
      expect(WeatherHelper.getWeatherDescription(61), 'Hujan Ringan');
      expect(WeatherHelper.getWeatherDescription(95), 'Badai Petir');

      expect(WeatherHelper.getWeatherIcon(0), Icons.wb_sunny_rounded);
      expect(WeatherHelper.getWeatherIcon(61), Icons.water_drop_rounded);
      expect(WeatherHelper.getWeatherIcon(95), Icons.flash_on_rounded);
    });
  });
}
