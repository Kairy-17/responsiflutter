class DailyForecast {
  final String date;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
  final int rainProbability;

  DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    required this.rainProbability,
  });

  /// Mengonversi tanggal ke nama hari bahasa Indonesia (Senin, Selasa, dll.)
  String get dayName {
    try {
      final parsed = DateTime.parse(date);
      final now = DateTime.now();
      if (parsed.year == now.year && parsed.month == now.month && parsed.day == now.day) {
        return 'Hari Ini';
      }
      final tomorrow = now.add(const Duration(days: 1));
      if (parsed.year == tomorrow.year && parsed.month == tomorrow.month && parsed.day == tomorrow.day) {
        return 'Besok';
      }
      const days = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu'
      ];
      return days[parsed.weekday - 1];
    } catch (_) {
      return date;
    }
  }

  /// Format tanggal singkat (e.g. "27 Nov")
  String get formattedDate {
    try {
      final parsed = DateTime.parse(date);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${parsed.day} ${months[parsed.month - 1]}';
    } catch (_) {
      return date;
    }
  }
}

class WeatherModel {
  final double temperature;
  final int relativeHumidity;
  final double apparentTemperature;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;
  final String time;
  final String timezone;
  final List<DailyForecast> dailyForecasts;

  WeatherModel({
    required this.temperature,
    required this.relativeHumidity,
    required this.apparentTemperature,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.time,
    required this.timezone,
    required this.dailyForecasts,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    final daily = json['daily'] as Map<String, dynamic>? ?? {};

    final times = (daily['time'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final weatherCodes = (daily['weather_code'] as List<dynamic>? ?? []).map((e) => (e as num).toInt()).toList();
    final maxTemps = (daily['temperature_2m_max'] as List<dynamic>? ?? []).map((e) => (e as num).toDouble()).toList();
    final minTemps = (daily['temperature_2m_min'] as List<dynamic>? ?? []).map((e) => (e as num).toDouble()).toList();
    final rainProbabilities = (daily['precipitation_probability_max'] as List<dynamic>? ?? [])
        .map((e) => (e as num).toInt())
        .toList();

    final List<DailyForecast> forecasts = [];
    final count = times.length;
    for (int i = 0; i < count; i++) {
      forecasts.add(DailyForecast(
        date: times[i],
        weatherCode: i < weatherCodes.length ? weatherCodes[i] : 0,
        tempMax: i < maxTemps.length ? maxTemps[i] : 0.0,
        tempMin: i < minTemps.length ? minTemps[i] : 0.0,
        rainProbability: i < rainProbabilities.length ? rainProbabilities[i] : 0,
      ));
    }

    return WeatherModel(
      temperature: (current['temperature_2m'] as num? ?? 0.0).toDouble(),
      relativeHumidity: (current['relative_humidity_2m'] as num? ?? 0).toInt(),
      apparentTemperature: (current['apparent_temperature'] as num? ?? 0.0).toDouble(),
      precipitation: (current['precipitation'] as num? ?? 0.0).toDouble(),
      weatherCode: (current['weather_code'] as num? ?? 0).toInt(),
      windSpeed: (current['wind_speed_10m'] as num? ?? 0.0).toDouble(),
      time: current['time'] as String? ?? '',
      timezone: json['timezone'] as String? ?? 'Auto',
      dailyForecasts: forecasts,
    );
  }
}
