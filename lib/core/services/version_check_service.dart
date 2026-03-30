import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';

class VersionCheckService {
  // Minimum gerekli versiyon (bu değer güncellenebilir)
  // Format: "1.1.1" (major.minor.patch)
  // TEST İÇİN: Mevcut versiyon 1.1.1 olduğu için, test için 1.1.2 yapıyoruz
  static const String minimumRequiredVersion = '1.1.1';

  // App Store ve Play Store URL'leri
  static const String iosAppStoreUrl =
      'https://apps.apple.com/app/idYOUR_APP_ID'; // App Store ID'yi buraya ekleyin
  static const String androidPlayStoreUrl =
      'https://play.google.com/store/apps/details?id=com.ciftcirehberi.app';

  /// Mevcut uygulama versiyonunu alır
  static Future<String> getCurrentVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      debugPrint('Versiyon bilgisi alınamadı: $e');
      return '1.0.0';
    }
  }

  /// Build number'ı alır
  static Future<int> getBuildNumber() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return int.tryParse(packageInfo.buildNumber) ?? 0;
    } catch (e) {
      debugPrint('Build number alınamadı: $e');
      return 0;
    }
  }

  /// Versiyonları karşılaştırır
  /// Returns: true if current version >= required version
  static bool compareVersions(String currentVersion, String requiredVersion) {
    try {
      final current = _parseVersion(currentVersion);
      final required = _parseVersion(requiredVersion);

      // Major version karşılaştırması
      if (current[0] > required[0]) return true;
      if (current[0] < required[0]) return false;

      // Minor version karşılaştırması
      if (current[1] > required[1]) return true;
      if (current[1] < required[1]) return false;

      // Patch version karşılaştırması
      return current[2] >= required[2];
    } catch (e) {
      debugPrint('Versiyon karşılaştırma hatası: $e');
      return true; // Hata durumunda devam et
    }
  }

  /// Versiyon string'ini [major, minor, patch] formatına çevirir
  static List<int> _parseVersion(String version) {
    // "1.1.1" -> [1, 1, 1]
    // "1.1.1+13" -> [1, 1, 1] (build number'ı atla)
    final parts = version.split('+')[0].split('.');
    return [
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
      int.tryParse(parts.length > 2 ? parts[2] : '0') ?? 0,
    ];
  }

  /// Uygulamanın güncel olup olmadığını kontrol eder
  static Future<bool> isVersionUpToDate() async {
    try {
      final currentVersion = await getCurrentVersion();
      return compareVersions(currentVersion, minimumRequiredVersion);
    } catch (e) {
      debugPrint('Versiyon kontrolü hatası: $e');
      return true; // Hata durumunda devam et
    }
  }

  /// Store URL'ini döndürür (platforma göre)
  static String getStoreUrl() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosAppStoreUrl;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return androidPlayStoreUrl;
    }
    return androidPlayStoreUrl; // Default
  }
}
