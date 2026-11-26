import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/location_model.dart';

class StorageService {
  static const String _favoritesKey = 'saved_favorite_locations';
  static const String _historyKey = 'saved_search_history';
  static const String _lastLocationKey = 'saved_last_location';

  final SharedPreferences? prefs;

  StorageService({this.prefs});

  Future<SharedPreferences> _getPrefs() async {
    return prefs ?? await SharedPreferences.getInstance();
  }

  /// Mengambil daftar lokasi favorit yang tersimpan
  Future<List<LocationModel>> getFavorites() async {
    try {
      final p = await _getPrefs();
      final List<String>? jsonList = p.getStringList(_favoritesKey);
      if (jsonList == null || jsonList.isEmpty) {
        return [];
      }

      return jsonList.map((item) {
        final Map<String, dynamic> map = json.decode(item) as Map<String, dynamic>;
        return LocationModel.fromJson(map);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Menyimpan lokasi ke daftar favorit
  Future<bool> saveFavorite(LocationModel location) async {
    try {
      final p = await _getPrefs();
      final favorites = await getFavorites();

      // Hindari duplikasi berdasarkan nama dan koordinat
      final exists = favorites.any(
        (item) => item.name == location.name && item.latitude == location.latitude && item.longitude == location.longitude,
      );

      if (!exists) {
        favorites.insert(0, location);
        final List<String> jsonList = favorites.map((item) => json.encode(item.toJson())).toList();
        return await p.setStringList(_favoritesKey, jsonList);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Menghapus lokasi dari daftar favorit
  Future<bool> removeFavorite(LocationModel location) async {
    try {
      final p = await _getPrefs();
      final favorites = await getFavorites();

      favorites.removeWhere(
        (item) => item.name == location.name && item.latitude == location.latitude && item.longitude == location.longitude,
      );

      final List<String> jsonList = favorites.map((item) => json.encode(item.toJson())).toList();
      return await p.setStringList(_favoritesKey, jsonList);
    } catch (_) {
      return false;
    }
  }

  /// Cek apakah suatu lokasi sudah masuk daftar favorit
  Future<bool> isFavorite(LocationModel location) async {
    final favorites = await getFavorites();
    return favorites.any(
      (item) => item.name == location.name && item.latitude == location.latitude && item.longitude == location.longitude,
    );
  }

  /// Mengambil daftar riwayat pencarian
  Future<List<LocationModel>> getSearchHistory() async {
    try {
      final p = await _getPrefs();
      final List<String>? jsonList = p.getStringList(_historyKey);
      if (jsonList == null || jsonList.isEmpty) {
        return [];
      }

      return jsonList.map((item) {
        final Map<String, dynamic> map = json.decode(item) as Map<String, dynamic>;
        return LocationModel.fromJson(map);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Menambahkan lokasi ke riwayat pencarian (maksimal 10 item terbaru)
  Future<void> addToSearchHistory(LocationModel location) async {
    try {
      final p = await _getPrefs();
      final history = await getSearchHistory();

      // Hapus jika sudah ada sebelumnya agar pindah ke urutan teratas
      history.removeWhere(
        (item) => item.name == location.name && item.latitude == location.latitude && item.longitude == location.longitude,
      );

      history.insert(0, location);

      // Batasi maksimal 10 riwayat
      if (history.length > 10) {
        history.removeRange(10, history.length);
      }

      final List<String> jsonList = history.map((item) => json.encode(item.toJson())).toList();
      await p.setStringList(_historyKey, jsonList);
    } catch (_) {}
  }

  /// Menghapus semua riwayat pencarian
  Future<void> clearSearchHistory() async {
    try {
      final p = await _getPrefs();
      await p.remove(_historyKey);
    } catch (_) {}
  }

  /// Mengambil lokasi terakhir yang dilihat
  Future<LocationModel?> getLastLocation() async {
    try {
      final p = await _getPrefs();
      final String? jsonStr = p.getString(_lastLocationKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final Map<String, dynamic> map = json.decode(jsonStr) as Map<String, dynamic>;
        return LocationModel.fromJson(map);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Menyimpan lokasi terakhir yang dipilih
  Future<void> saveLastLocation(LocationModel location) async {
    try {
      final p = await _getPrefs();
      final String jsonStr = json.encode(location.toJson());
      await p.setString(_lastLocationKey, jsonStr);
    } catch (_) {}
  }
}
