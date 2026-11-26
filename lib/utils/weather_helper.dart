import 'package:flutter/material.dart';

class WeatherHelper {
  /// Mengembalikan deskripsi kondisi cuaca sesuai kode WMO
  static String getWeatherDescription(int code) {
    switch (code) {
      case 0:
        return 'Cerah';
      case 1:
        return 'Cerah Berawan';
      case 2:
        return 'Sebagian Berawan';
      case 3:
        return 'Berawan Tebal';
      case 45:
        return 'Berkabut';
      case 48:
        return 'Kabut Tebal Berembun';
      case 51:
        return 'Gerimis Ringan';
      case 53:
        return 'Gerimis Sedang';
      case 55:
        return 'Gerimis Lebat';
      case 56:
      case 57:
        return 'Gerimis Dingin';
      case 61:
        return 'Hujan Ringan';
      case 63:
        return 'Hujan Sedang';
      case 65:
        return 'Hujan Lebat';
      case 66:
      case 67:
        return 'Hujan Dingin';
      case 71:
        return 'Salju Ringan';
      case 73:
        return 'Salju Sedang';
      case 75:
      case 77:
        return 'Salju Lebat';
      case 80:
        return 'Hujan Deras Sesaat';
      case 81:
        return 'Hujan Deras Sedang';
      case 82:
        return 'Hujan Badai Sesaat';
      case 85:
      case 86:
        return 'Hujan Salju Deras';
      case 95:
        return 'Badai Petir';
      case 96:
      case 99:
        return 'Badai Petir & Hujan Es';
      default:
        return 'Kondisi Cuaca Umum';
    }
  }

  /// Mengembalikan ikon representatif untuk kode cuaca WMO
  static IconData getWeatherIcon(int code) {
    switch (code) {
      case 0:
        return Icons.wb_sunny_rounded;
      case 1:
      case 2:
        return Icons.wb_cloudy_rounded;
      case 3:
        return Icons.cloud_rounded;
      case 45:
      case 48:
        return Icons.cloud_queue_rounded;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return Icons.grain_rounded;
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
        return Icons.water_drop_rounded;
      case 71:
      case 73:
      case 75:
      case 77:
        return Icons.ac_unit_rounded;
      case 80:
      case 81:
      case 82:
        return Icons.beach_access_rounded;
      case 85:
      case 86:
        return Icons.severe_cold_rounded;
      case 95:
      case 96:
      case 99:
        return Icons.flash_on_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }

  /// Warna aksen gradient berdasarkan kode cuaca WMO
  static List<Color> getWeatherGradient(int code) {
    if (code == 0) {
      // Cerah - Warm orange & yellow/blue
      return [
        const Color(0xFF2980B9),
        const Color(0xFF6DD5FA),
        const Color(0xFFF39C12),
      ];
    } else if (code >= 1 && code <= 3) {
      // Berawan - Soft blue and light grey
      return [
        const Color(0xFF3A7BD5),
        const Color(0xFF3A6073),
      ];
    } else if (code >= 51 && code <= 67) {
      // Hujan - Deep moody blue
      return [
        const Color(0xFF1F1C2C),
        const Color(0xFF928DAB),
      ];
    } else if (code >= 80 && code <= 82) {
      // Hujan deras
      return [
        const Color(0xFF2C3E50),
        const Color(0xFF4CA1AF),
      ];
    } else if (code >= 95) {
      // Badai petir
      return [
        const Color(0xFF0F2027),
        const Color(0xFF203A43),
        const Color(0xFF2C5364),
      ];
    } else {
      // Default
      return [
        const Color(0xFF2193B0),
        const Color(0xFF6DD5ED),
      ];
    }
  }
}
