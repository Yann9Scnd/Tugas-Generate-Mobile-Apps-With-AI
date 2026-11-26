import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../constants/storage_keys.dart';

class StorageService extends GetxService {
  GetStorage? _box;
  GetStorage get box {
    try {
      _box ??= GetStorage();
    } catch (_) {}
    return _box ?? GetStorage();
  }

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<StorageService> init() async {
    try {
      await GetStorage.init();
    } catch (_) {}
    _box = GetStorage();
    return this;
  }

  // Secure Storage (Tokens with fallback to GetStorage for Web compatibility)
  Future<void> saveAccessToken(String token) async {
    try {
      await _secureStorage.write(key: StorageKeys.accessToken, value: token);
    } catch (_) {
      box.write(StorageKeys.accessToken, token);
    }
  }

  Future<String?> getAccessToken() async {
    try {
      final t = await _secureStorage.read(key: StorageKeys.accessToken);
      if (t != null) return t;
    } catch (_) {}
    return box.read<String>(StorageKeys.accessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    try {
      await _secureStorage.write(key: StorageKeys.refreshToken, value: token);
    } catch (_) {
      box.write(StorageKeys.refreshToken, token);
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      final t = await _secureStorage.read(key: StorageKeys.refreshToken);
      if (t != null) return t;
    } catch (_) {}
    return box.read<String>(StorageKeys.refreshToken);
  }

  Future<void> clearTokens() async {
    try {
      await _secureStorage.delete(key: StorageKeys.accessToken);
      await _secureStorage.delete(key: StorageKeys.refreshToken);
    } catch (_) {}
    box.remove(StorageKeys.accessToken);
    box.remove(StorageKeys.refreshToken);
  }

  // General Storage
  bool get isFirstLaunch => box.read<bool>(StorageKeys.isFirstLaunch) ?? true;
  Future<void> setFirstLaunchCompleted() => box.write(StorageKeys.isFirstLaunch, false);

  bool get isGridView => box.read<bool>(StorageKeys.isGridViewPreference) ?? true;
  Future<void> setGridView(bool value) => box.write(StorageKeys.isGridViewPreference, value);

  List<String> getSearchHistory() {
    final list = box.read<List<dynamic>>(StorageKeys.searchHistory);
    return list?.cast<String>() ?? [];
  }

  Future<void> saveSearchQuery(String query) async {
    if (query.trim().isEmpty) return;
    List<String> history = getSearchHistory();
    history.removeWhere((item) => item.toLowerCase() == query.trim().toLowerCase());
    history.insert(0, query.trim());
    if (history.length > 10) {
      history = history.sublist(0, 10);
    }
    await box.write(StorageKeys.searchHistory, history);
  }

  Future<void> clearSearchHistory() => box.remove(StorageKeys.searchHistory);

  List<String> getRecentlyViewedIds() {
    final list = box.read<List<dynamic>>(StorageKeys.recentlyViewed);
    return list?.cast<String>() ?? [];
  }

  Future<void> addRecentlyViewed(String productId) async {
    List<String> ids = getRecentlyViewedIds();
    ids.removeWhere((id) => id == productId);
    ids.insert(0, productId);
    if (ids.length > 20) {
      ids = ids.sublist(0, 20);
    }
    await box.write(StorageKeys.recentlyViewed, ids);
  }
}
