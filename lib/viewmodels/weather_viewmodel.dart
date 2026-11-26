import 'package:flutter/foundation.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../services/storage_service.dart';
import '../services/weather_api_service.dart';

class WeatherViewModel extends ChangeNotifier {
  final WeatherApiService _apiService;
  final StorageService _storageService;

  WeatherViewModel({
    WeatherApiService? apiService,
    StorageService? storageService,
  })  : _apiService = apiService ?? WeatherApiService(),
        _storageService = storageService ?? StorageService();

  // State Lokasi & Cuaca
  LocationModel? _currentLocation;
  WeatherModel? _currentWeather;
  bool _isLoadingWeather = false;
  String? _weatherError;

  // State Pencarian
  List<LocationModel> _searchResults = [];
  bool _isSearching = false;
  String? _searchError;
  String _lastSearchQuery = '';

  // State Penyimpanan Lokal (Favorit & Riwayat)
  List<LocationModel> _favorites = [];
  List<LocationModel> _searchHistory = [];

  // Getters
  LocationModel? get currentLocation => _currentLocation;
  WeatherModel? get currentWeather => _currentWeather;
  bool get isLoadingWeather => _isLoadingWeather;
  String? get weatherError => _weatherError;

  List<LocationModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get searchError => _searchError;
  String get lastSearchQuery => _lastSearchQuery;

  List<LocationModel> get favorites => _favorites;
  List<LocationModel> get searchHistory => _searchHistory;

  bool get isCurrentLocationFavorite {
    if (_currentLocation == null) return false;
    return isLocationFavorite(_currentLocation!);
  }

  bool isLocationFavorite(LocationModel location) {
    return _favorites.any(
      (item) => item.name == location.name && item.latitude == location.latitude && item.longitude == location.longitude,
    );
  }

  /// Inisialisasi ViewModel saat aplikasi pertama kali dibuka
  Future<void> initialize() async {
    await loadFavorites();
    await loadSearchHistory();

    // Jika favorit masih kosong pada instalasi pertama, tambahkan contoh favorit
    if (_favorites.isEmpty) {
      final defaultFav = LocationModel(
        id: 1650357,
        name: 'Bandung',
        latitude: -6.90389,
        longitude: 107.61861,
        country: 'Indonesia',
        admin1: 'Jawa Barat',
        countryCode: 'ID',
      );
      await _storageService.saveFavorite(defaultFav);
      await loadFavorites();
    }

    // Ambil lokasi terakhir dari penyimpanan lokal atau gunakan lokasi default (Jakarta)
    final lastLoc = await _storageService.getLastLocation();
    final initialLocation = lastLoc ?? LocationModel.defaultLocation();
    await selectLocation(initialLocation, saveToHistory: false);
  }

  /// Memuat daftar lokasi favorit dari penyimpanan lokal
  Future<void> loadFavorites() async {
    _favorites = await _storageService.getFavorites();
    notifyListeners();
  }

  /// Memuat daftar riwayat pencarian dari penyimpanan lokal
  Future<void> loadSearchHistory() async {
    _searchHistory = await _storageService.getSearchHistory();
    notifyListeners();
  }

  /// Memilih lokasi untuk ditampilkan cuacanya
  Future<void> selectLocation(LocationModel location, {bool saveToHistory = true}) async {
    _currentLocation = location;
    await _storageService.saveLastLocation(location);

    if (saveToHistory) {
      await _storageService.addToSearchHistory(location);
      await loadSearchHistory();
    }

    notifyListeners();
    await fetchWeatherForCurrentLocation();
  }

  /// Mengambil data cuaca dari Open-Meteo API untuk lokasi yang sedang aktif
  Future<void> fetchWeatherForCurrentLocation() async {
    if (_currentLocation == null) return;

    _isLoadingWeather = true;
    _weatherError = null;
    notifyListeners();

    try {
      final weather = await _apiService.fetchWeather(
        _currentLocation!.latitude,
        _currentLocation!.longitude,
      );
      _currentWeather = weather;
      _weatherError = null;
    } catch (e) {
      _weatherError = e.toString().replaceFirst('Exception: ', '');
      _currentWeather = null;
    } finally {
      _isLoadingWeather = false;
      notifyListeners();
    }
  }

  /// Melakukan pencarian lokasi menggunakan Geocoding API Open-Meteo
  Future<void> searchLocations(String query) async {
    final trimmed = query.trim();
    _lastSearchQuery = trimmed;

    if (trimmed.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      _searchError = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      final results = await _apiService.searchLocations(trimmed);
      _searchResults = results;
      _searchError = null;
    } catch (e) {
      _searchError = e.toString().replaceFirst('Exception: ', '');
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Membersihkan hasil pencarian saat input dikosongkan
  void clearSearch() {
    _searchResults = [];
    _isSearching = false;
    _searchError = null;
    _lastSearchQuery = '';
    notifyListeners();
  }

  /// Menambah atau menghapus lokasi dari daftar favorit (toggle)
  Future<void> toggleFavorite(LocationModel location) async {
    final alreadyFavorite = isLocationFavorite(location);
    if (alreadyFavorite) {
      await _storageService.removeFavorite(location);
    } else {
      await _storageService.saveFavorite(location);
    }
    await loadFavorites();
  }

  /// Menghapus lokasi dari daftar favorit
  Future<void> removeFromFavorites(LocationModel location) async {
    await _storageService.removeFavorite(location);
    await loadFavorites();
  }

  /// Menghapus riwayat pencarian
  Future<void> clearHistory() async {
    await _storageService.clearSearchHistory();
    _searchHistory = [];
    notifyListeners();
  }
}
