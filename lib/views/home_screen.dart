import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/weather_helper.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../widgets/daily_forecast_card.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_metric_card.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WeatherViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 20, color: Color(0xFF1E88E5)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    viewModel.currentLocation?.name ?? 'Pilih Lokasi',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (viewModel.currentLocation != null)
              Padding(
                padding: const EdgeInsets.only(left: 26),
                child: Text(
                  viewModel.currentLocation!.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        actions: [
          // Tombol Toggle Favorit untuk lokasi saat ini
          if (viewModel.currentLocation != null)
            IconButton(
              tooltip: viewModel.isCurrentLocationFavorite
                  ? 'Hapus dari Favorit'
                  : 'Simpan ke Favorit',
              icon: Icon(
                viewModel.isCurrentLocationFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: viewModel.isCurrentLocationFavorite ? Colors.redAccent : null,
              ),
              onPressed: () {
                viewModel.toggleFavorite(viewModel.currentLocation!);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      viewModel.isLocationFavorite(viewModel.currentLocation!)
                          ? '${viewModel.currentLocation!.name} ditambahkan ke Favorit'
                          : '${viewModel.currentLocation!.name} dihapus dari Favorit',
                    ),
                  ),
                );
              },
            ),

          // Tombol Pencarian Lokasi
          IconButton(
            tooltip: 'Cari Kota',
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(context, viewModel),
    );
  }

  Widget _buildBody(BuildContext context, WeatherViewModel viewModel) {
    // 1. Kondisi Loading
    if (viewModel.isLoadingWeather && viewModel.currentWeather == null) {
      return const LoadingStateView(message: 'Mengambil data cuaca terkini...');
    }

    // 2. Kondisi Error
    if (viewModel.weatherError != null && viewModel.currentWeather == null) {
      return ErrorStateView(
        errorMessage: viewModel.weatherError!,
        onRetry: () => viewModel.fetchWeatherForCurrentLocation(),
      );
    }

    // 3. Kondisi Data Kosong
    if (viewModel.currentWeather == null) {
      return EmptyStateView(
        title: 'Belum Ada Data Cuaca',
        subtitle: 'Silakan pilih atau cari kota untuk menampilkan informasi cuaca.',
        action: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          },
          icon: const Icon(Icons.search),
          label: const Text('Cari Kota Sekarang'),
        ),
      );
    }

    final weather = viewModel.currentWeather!;
    final weatherDesc = WeatherHelper.getWeatherDescription(weather.weatherCode);
    final weatherIcon = WeatherHelper.getWeatherIcon(weather.weatherCode);
    final gradientColors = WeatherHelper.getWeatherGradient(weather.weatherCode);

    return RefreshIndicator(
      onRefresh: () => viewModel.fetchWeatherForCurrentLocation(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kartu Utama Cuaca Saat Ini (Hero Weather Card)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors.first.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cuaca Saat Ini',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            weatherDesc,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          weatherIcon,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        weather.temperature.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                        ),
                      ),
                      const Text(
                        '°C',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Terasa seperti ${weather.apparentTemperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Bagian Informasi Tambahan (Grid Metrik Cuaca)
            Text(
              'Informasi Tambahan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                WeatherMetricCard(
                  icon: Icons.water_drop_outlined,
                  label: 'Kelembapan',
                  value: '${weather.relativeHumidity}',
                  unit: '%',
                  iconColor: const Color(0xFF0288D1),
                ),
                WeatherMetricCard(
                  icon: Icons.air_rounded,
                  label: 'Kecepatan Angin',
                  value: weather.windSpeed.toStringAsFixed(1),
                  unit: 'km/jam',
                  iconColor: const Color(0xFF26A69A),
                ),
                WeatherMetricCard(
                  icon: Icons.umbrella_outlined,
                  label: 'Peluang Hujan',
                  value: weather.dailyForecasts.isNotEmpty
                      ? '${weather.dailyForecasts.first.rainProbability}'
                      : '0',
                  unit: '%',
                  iconColor: const Color(0xFF5C6BC0),
                ),
                WeatherMetricCard(
                  icon: Icons.grain_rounded,
                  label: 'Curah Hujan',
                  value: weather.precipitation.toStringAsFixed(1),
                  unit: 'mm',
                  iconColor: const Color(0xFF00ACC1),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Bagian Prakiraan Cuaca Beberapa Hari Ke Depan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Perkiraan Cuaca 7 Hari',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Maks / Min',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: weather.dailyForecasts.length,
              itemBuilder: (context, index) {
                return DailyForecastCard(
                  forecast: weather.dailyForecasts[index],
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
