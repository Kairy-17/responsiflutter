import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/location_model.dart';
import '../models/weather_model.dart';

class WeatherApiService {
  static const String _geoBaseUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  static const String _weatherBaseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const Duration _timeoutDuration = Duration(seconds: 15);

  final http.Client _client;

  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Mencari daftar lokasi berdasarkan kata kunci nama kota
  Future<List<LocationModel>> searchLocations(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return [];
    }

    final url = Uri.parse(
      '$_geoBaseUrl?name=${Uri.encodeQueryComponent(trimmedQuery)}&count=10&language=id&format=json',
    );

    try {
      final response = await _client.get(url).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body) as Map<String, dynamic>;
        if (data.containsKey('results') && data['results'] is List) {
          final List<dynamic> results = data['results'] as List<dynamic>;
          return results.map((item) => LocationModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        return [];
      } else {
        throw HttpException('Gagal memuat hasil pencarian (Status: ${response.statusCode})');
      }
    } on SocketException {
      throw const SocketException('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on TimeoutException {
      throw TimeoutException('Koneksi terputus. Waktu permintaan pencarian habis.');
    } catch (e) {
      if (e is SocketException || e is TimeoutException || e is HttpException) {
        rethrow;
      }
      throw Exception('Terjadi kesalahan saat mencari kota: $e');
    }
  }

  /// Mengambil data cuaca lengkap (saat ini & harian) berdasarkan koordinat lintang & bujur
  Future<WeatherModel> fetchWeather(double latitude, double longitude) async {
    final url = Uri.parse(
      '$_weatherBaseUrl?latitude=$latitude&longitude=$longitude'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max'
      '&timezone=auto',
    );

    try {
      final response = await _client.get(url).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body) as Map<String, dynamic>;
        return WeatherModel.fromJson(data);
      } else {
        throw HttpException('Gagal mengambil data cuaca dari server (Status: ${response.statusCode})');
      }
    } on SocketException {
      throw const SocketException('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on TimeoutException {
      throw TimeoutException('Waktu permintaan data cuaca habis. Silakan coba lagi.');
    } catch (e) {
      if (e is SocketException || e is TimeoutException || e is HttpException) {
        rethrow;
      }
      throw Exception('Terjadi kesalahan saat memuat cuaca: $e');
    }
  }
}
