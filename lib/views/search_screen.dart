import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/location_model.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../widgets/state_views.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<WeatherViewModel>().searchLocations(widget.initialQuery!);
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query, WeatherViewModel viewModel) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        viewModel.searchLocations(query);
      }
    });
  }

  void _selectLocationAndPop(BuildContext context, WeatherViewModel viewModel, LocationModel location) {
    viewModel.selectLocation(location);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WeatherViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Lokasi'),
      ),
      body: Column(
        children: [
          // Input Pencarian Kota
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              autofocus: false,
              textInputAction: TextInputAction.search,
              onSubmitted: (query) => viewModel.searchLocations(query),
              onChanged: (query) => _onSearchChanged(query, viewModel),
              decoration: InputDecoration(
                hintText: 'Ketik nama kota (misal: Bandung, Surabaya)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          viewModel.clearSearch();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Konten Hasil / Favorit / Riwayat
          Expanded(
            child: _buildSearchContent(context, viewModel, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchContent(BuildContext context, WeatherViewModel viewModel, bool isDark) {
    // 1. Sedang melakukan request API Geocoding
    if (viewModel.isSearching) {
      return const LoadingStateView(message: 'Mencari lokasi melalui Open-Meteo API...');
    }

    // 2. Error saat request API
    if (viewModel.searchError != null) {
      return ErrorStateView(
        errorMessage: viewModel.searchError!,
        onRetry: () => viewModel.searchLocations(_searchController.text),
      );
    }

    // 3. Tampilkan hasil pencarian jika pengguna sudah mengetik
    if (_searchController.text.trim().isNotEmpty) {
      if (viewModel.searchResults.isEmpty) {
        return EmptyStateView(
          title: 'Lokasi Tidak Ditemukan',
          subtitle: 'Tidak ada hasil untuk "${_searchController.text.trim()}". Periksa ejaan nama kota.',
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: viewModel.searchResults.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final location = viewModel.searchResults[index];
          final isFav = viewModel.isLocationFavorite(location);

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1E88E5).withValues(alpha: 0.12),
              child: const Icon(Icons.location_city_rounded, color: Color(0xFF1E88E5)),
            ),
            title: Text(
              location.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(location.subtitle),
            trailing: IconButton(
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? Colors.redAccent : null,
              ),
              onPressed: () {
                viewModel.toggleFavorite(location);
              },
            ),
            onTap: () => _selectLocationAndPop(context, viewModel, location),
          );
        },
      );
    }

    // 4. Default: Tampilkan Favorit dan Riwayat Pencarian dari Local Storage
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Bagian Lokasi Favorit
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
                const SizedBox(width: 6),
                Text(
                  'Lokasi Favorit',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            Text(
              '${viewModel.favorites.length} tersimpan',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (viewModel.favorites.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Belum ada lokasi favorit. Tekan ikon hati pada kota untuk menyimpannya.',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
              textAlign: TextAlign.center,
            ),
          )
        else
          ...viewModel.favorites.map((location) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                title: Text(
                  location.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(location.subtitle),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: 'Hapus Favorit',
                  onPressed: () => viewModel.removeFromFavorites(location),
                ),
                onTap: () => _selectLocationAndPop(context, viewModel, location),
              ),
            );
          }),

        const SizedBox(height: 24),

        // Bagian Riwayat Pencarian
        if (viewModel.searchHistory.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded, color: Colors.blueGrey, size: 22),
                  const SizedBox(width: 6),
                  Text(
                    'Riwayat Pencarian',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => viewModel.clearHistory(),
                child: const Text('Hapus Semua', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...viewModel.searchHistory.map((location) {
            return ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: const Icon(Icons.history_rounded, size: 20, color: Colors.grey),
              title: Text(location.name),
              subtitle: Text(location.subtitle, style: const TextStyle(fontSize: 11)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
              onTap: () => _selectLocationAndPop(context, viewModel, location),
            );
          }),
        ],
      ],
    );
  }
}
