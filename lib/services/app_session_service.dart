import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central configuration & session storage backed by [SharedPreferences].
/// Holds the single source of truth for API URL, company ID (`cid`),
/// real-time location (`lt`, `ln`), real `device_id`, and session `token`.
class AppSessionService {
  AppSessionService._();

  // Single place defining the base URL, default CID, and fallback coordinates
  static const String _envApiUrl = String.fromEnvironment('API_URL');
  static const String defaultApiUrl = _envApiUrl != ''
      ? _envApiUrl
      : 'https://truechit.in/ai/api/m_api/';
  static const String defaultCid = '33331111';
  static const String defaultLt = '11';
  static const String defaultLn = '11';
  static const String defaultAppVersion = '1.0.0';
  static const int maxDeviceIdLength = 40;

  // Ledger category constants matching API (`led_cat`)
  static const int ledCatCompanyRegister = 1;
  static const int ledCatJoinChit = 2;

  static const MethodChannel _appInfoChannel = MethodChannel(
    'com.truechit.app/app_info',
  );

  // SharedPreferences keys
  static const String keyApiUrl = 'api_url';
  static const String keyCid = 'cid';
  static const String keyLt = 'lt';
  static const String keyLn = 'ln';
  static const String keyDeviceId = 'device_id';
  static const String keyAppVersion = 'app_version';
  static const String keyToken = 'token';
  static const String keyFToken = 'f_token';
  static const String keyFcmToken = 'fcm_token';
  static const String keyUserId = 'user_id';
  static const String keyCompName = 'comp_name';
  static const String keyMobile = 'mobile';
  static const String keyLedCat = 'led_cat';
  static const String keyReferCode = 'refer_code';
  static const String keyReferrerCode = 'referrer_code';
  static const String keyIsNewUser = 'is_new_user';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyCompanyDashboardReached = 'company_dashboard_reached';
  static const String keyJoinChitHomeReached = 'join_chit_home_reached';

  static SharedPreferences? _prefs;
  static Future<Map<String, String>>? _inFlightLocationFetch;

  @visibleForTesting
  static void resetForTesting() {
    _prefs = null;
    _inFlightLocationFetch = null;
  }

  static Future<SharedPreferences> get prefs async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  static bool _isValidCoordinate(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final parsed = double.tryParse(trimmed);
    return parsed != null && parsed.isFinite && parsed > 0.0;
  }

  /// Stores base URL, default CID, fallback coordinates (`11`), and real
  /// device ID immediately before UI starts without blocking on GPS dialogs.
  static Future<void> initializeBasicDefaults() async {
    final p = await prefs;
    await p.setString(keyApiUrl, defaultApiUrl);
    if ((p.getString(keyCid) ?? '').isEmpty) {
      await p.setString(keyCid, defaultCid);
    }
    if (!_isValidCoordinate(p.getString(keyLt))) {
      await p.setString(keyLt, defaultLt);
    }
    if (!_isValidCoordinate(p.getString(keyLn))) {
      await p.setString(keyLn, defaultLn);
    }
    await fetchAndSaveDeviceId();
    await fetchAndSaveAppVersion();
  }

  /// Fetches the installed app's version name dynamically from platform
  /// package metadata and saves it to [SharedPreferences].
  static Future<String> fetchAndSaveAppVersion() async {
    final p = await prefs;
    String version = p.getString(keyAppVersion) ?? '';

    try {
      final platformVersion = await _appInfoChannel.invokeMethod<String>(
        'getAppVersion',
      );
      if (platformVersion != null && platformVersion.trim().isNotEmpty) {
        version = platformVersion.trim();
      }
    } catch (_) {
      // Keep cached app version if platform query fails
    }

    if (version.isEmpty) {
      version = defaultAppVersion;
    }

    await p.setString(keyAppVersion, version);
    return version;
  }

  /// Initializes base URL, CID, real device ID, real-time latitude/longitude,
  /// and initial token in [SharedPreferences] when the app starts.
  static Future<void> initializeAppContext() async {
    await initializeBasicDefaults();
    await fetchAndSaveLocation();
  }

  static String _sanitizeDeviceId(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'unknown_device';
    if (trimmed.length <= maxDeviceIdLength) return trimmed;
    return trimmed.substring(0, maxDeviceIdLength);
  }

  static String _generateShortWebDeviceId(String browserName) {
    final cleanBrowser = browserName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final prefix = cleanBrowser.isNotEmpty ? cleanBrowser : 'browser';
    final rand = Random();
    final suffix = List.generate(
      8,
      (_) => rand.nextInt(16).toRadixString(16),
    ).join();
    return _sanitizeDeviceId('web_${prefix}_$suffix');
  }

  /// Fetches the platform's real device identifier and saves a DB-safe
  /// (<= [maxDeviceIdLength] chars) identifier to [SharedPreferences].
  static Future<String> fetchAndSaveDeviceId() async {
    final p = await prefs;
    final cached = (p.getString(keyDeviceId) ?? '').trim();
    String deviceId = (cached.isNotEmpty && cached.length <= maxDeviceIdLength)
        ? cached
        : '';

    try {
      final deviceInfo = DeviceInfoPlugin();
      if (kIsWeb) {
        if (deviceId.isEmpty || deviceId.startsWith('Mozilla/')) {
          final webInfo = await deviceInfo.webBrowserInfo;
          deviceId = _generateShortWebDeviceId(webInfo.browserName.name);
        }
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id.isNotEmpty
            ? androidInfo.id
            : '${androidInfo.brand}_${androidInfo.model}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? iosInfo.utsname.machine;
      } else if (Platform.isWindows) {
        final winInfo = await deviceInfo.windowsInfo;
        deviceId = winInfo.deviceId;
      } else if (Platform.isMacOS) {
        final macInfo = await deviceInfo.macOsInfo;
        deviceId = macInfo.systemGUID ?? macInfo.computerName;
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        deviceId = linuxInfo.machineId ?? linuxInfo.name;
      }
    } catch (_) {
      // Keep previously cached or fallback device ID if platform query fails
    }

    deviceId = _sanitizeDeviceId(deviceId);
    await p.setString(keyDeviceId, deviceId);
    return deviceId;
  }

  /// Requests location permission if needed (when [requestPermission] is true),
  /// reads current latitude & longitude, and saves `lt` & `ln` into
  /// [SharedPreferences]. Falls back to static `'11'` immediately if permission
  /// is denied, location services are off, or lookup fails/times out.
  static Future<Map<String, String>> fetchAndSaveLocation({
    bool requestPermission = true,
    Duration timeout = const Duration(seconds: 5),
  }) {
    final active = _inFlightLocationFetch;
    if (active != null) return active;

    final future = _fetchAndSaveLocationInternal(
      requestPermission: requestPermission,
      timeout: timeout,
    ).whenComplete(() {
      _inFlightLocationFetch = null;
    });
    _inFlightLocationFetch = future;
    return future;
  }

  /// Non-prompting, fast location lookup for API calls (such as Login):
  /// returns already-cached coordinates immediately, or performs a brief
  /// lookup only if permission is already granted; otherwise returns `'11'`.
  static Future<Map<String, String>> getLocationOrDefault() async {
    final lt = await getLt();
    final ln = await getLn();
    if (lt != defaultLt && ln != defaultLn) {
      return {'lt': lt, 'ln': ln};
    }
    return fetchAndSaveLocation(
      requestPermission: false,
      timeout: const Duration(seconds: 2),
    );
  }

  static Future<Map<String, String>> _fetchAndSaveLocationInternal({
    required bool requestPermission,
    required Duration timeout,
  }) async {
    final p = await prefs;
    final cachedLt = p.getString(keyLt);
    final cachedLn = p.getString(keyLn);
    String lt = _isValidCoordinate(cachedLt) ? cachedLt! : defaultLt;
    String ln = _isValidCoordinate(cachedLn) ? cachedLn! : defaultLn;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 2), onTimeout: () => false);
      if (!serviceEnabled) {
        lt = defaultLt;
        ln = defaultLn;
      } else {
        LocationPermission permission = await Geolocator.checkPermission()
            .timeout(
              const Duration(seconds: 2),
              onTimeout: () => LocationPermission.denied,
            );
        if (permission == LocationPermission.denied && requestPermission) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          Position? position;
          try {
            position = await Geolocator.getCurrentPosition(
              locationSettings: LocationSettings(
                accuracy: LocationAccuracy.medium,
                timeLimit: timeout,
              ),
            );
          } catch (_) {
            if (!kIsWeb) {
              try {
                position = await Geolocator.getLastKnownPosition();
              } catch (_) {}
            }
          }

          if (position != null &&
              position.latitude.isFinite &&
              position.longitude.isFinite &&
              position.latitude > 0.0 &&
              position.longitude > 0.0) {
            lt = position.latitude.toString();
            ln = position.longitude.toString();
          } else {
            lt = defaultLt;
            ln = defaultLn;
          }
        } else {
          // Location permission not granted: always use dummy coordinates ('11', '11').
          lt = defaultLt;
          ln = defaultLn;
        }
      }
    } catch (_) {
      lt = defaultLt;
      ln = defaultLn;
    }

    await p.setString(keyLt, lt);
    await p.setString(keyLn, ln);
    return {'lt': lt, 'ln': ln};
  }

  static Future<String> getApiUrl() async {
    final p = await prefs;
    final url = p.getString(keyApiUrl);
    if (url != null && url.isNotEmpty) return url;
    await p.setString(keyApiUrl, defaultApiUrl);
    return defaultApiUrl;
  }

  static Future<String> getCid() async {
    final p = await prefs;
    final cid = p.getString(keyCid);
    if (cid != null && cid.isNotEmpty) return cid;
    await p.setString(keyCid, defaultCid);
    return defaultCid;
  }

  static Future<String> getDeviceId() async {
    final p = await prefs;
    final id = (p.getString(keyDeviceId) ?? '').trim();
    if (id.isNotEmpty &&
        id.length <= maxDeviceIdLength &&
        !(kIsWeb && id.startsWith('Mozilla/'))) {
      return id;
    }
    return fetchAndSaveDeviceId();
  }

  static Future<String> getAppVersion() async {
    final fetched = await fetchAndSaveAppVersion();
    if (fetched.isNotEmpty) return fetched;
    final p = await prefs;
    final cached = (p.getString(keyAppVersion) ?? '').trim();
    return cached.isNotEmpty ? cached : defaultAppVersion;
  }

  static Future<String> getLt() async {
    final p = await prefs;
    final lt = p.getString(keyLt);
    if (_isValidCoordinate(lt)) return lt!;
    await p.setString(keyLt, defaultLt);
    return defaultLt;
  }

  static Future<String> getLn() async {
    final p = await prefs;
    final ln = p.getString(keyLn);
    if (_isValidCoordinate(ln)) return ln!;
    await p.setString(keyLn, defaultLn);
    return defaultLn;
  }

  static Future<String> getToken() async {
    final p = await prefs;
    return p.getString(keyToken) ?? '';
  }

  static Future<String> getFToken() async {
    final p = await prefs;
    final fToken = (p.getString(keyFToken) ?? '').trim();
    if (fToken.isNotEmpty) return fToken;
    return p.getString(keyToken) ?? '';
  }

  static Future<String> getFcmToken() async {
    final p = await prefs;
    return (p.getString(keyFcmToken) ?? '').trim();
  }

  static Future<void> setFcmToken(String fcmToken) async {
    final p = await prefs;
    final cleaned = fcmToken.trim();
    if (cleaned.isNotEmpty) {
      await p.setString(keyFcmToken, cleaned);
    }
  }

  static Future<bool> isNewUser() async {
    final p = await prefs;
    return p.getBool(keyIsNewUser) == true;
  }

  static Future<String> getReferCode() async {
    final p = await prefs;
    final code = (p.getString(keyReferCode) ?? '').trim();
    return code.toLowerCase() == 'null' ? '' : code;
  }

  static Future<void> setReferCode(String code) async {
    final p = await prefs;
    final cleaned = code.trim();
    if (cleaned.isNotEmpty && cleaned.toLowerCase() != 'null') {
      await p.setString(keyReferCode, cleaned);
    }
  }

  static Future<int?> getUserId() async {
    final p = await prefs;
    return p.getInt(keyUserId);
  }

  static Future<String> getMobile() async {
    final p = await prefs;
    return p.getString(keyMobile) ?? '';
  }

  static Future<int?> getLedCat() async {
    final p = await prefs;
    return p.getInt(keyLedCat);
  }

  static Future<void> setLedCat(int ledCat) async {
    final p = await prefs;
    await p.setInt(keyLedCat, ledCat);
  }

  static Future<bool> isLoggedIn() async {
    final p = await prefs;
    return p.getBool(keyIsLoggedIn) == true;
  }

  static Future<bool> isCompanyDashboardReached() async {
    final p = await prefs;
    return p.getBool(keyCompanyDashboardReached) == true;
  }

  static Future<void> setCompanyDashboardReached(bool reached) async {
    final p = await prefs;
    await p.setBool(keyCompanyDashboardReached, reached);
  }

  static Future<bool> isJoinChitHomeReached() async {
    final p = await prefs;
    return p.getBool(keyJoinChitHomeReached) == true;
  }

  static Future<void> setJoinChitHomeReached(bool reached) async {
    final p = await prefs;
    await p.setBool(keyJoinChitHomeReached, reached);
  }

  /// Saves fields returned by Login (`type: 1001`) API into [SharedPreferences].
  static Future<void> saveLoginResponse(Map<String, dynamic> data) async {
    final p = await prefs;
    final parsedUserId = int.tryParse('${data['user_id']}');
    if (parsedUserId != null) {
      await p.setInt(keyUserId, parsedUserId);
    }
    if (data['cid'] != null && '${data['cid']}'.isNotEmpty) {
      await p.setString(keyCid, '${data['cid']}');
    }
    if (data['comp_name'] != null) {
      await p.setString(keyCompName, '${data['comp_name']}');
    }
    if (data['mobile'] != null) {
      await p.setString(keyMobile, '${data['mobile']}');
    }
    await _saveLedCatIfValid(p, data['led_cat'], clearIfInvalid: true);
    final referCode = (data['refer_code'] ?? '').toString().trim();
    if (referCode.isNotEmpty && referCode.toLowerCase() != 'null') {
      await p.setString(keyReferCode, referCode);
    }
    final referrerCode = (data['referrer_code'] ?? '').toString().trim();
    if (referrerCode.isNotEmpty && referrerCode.toLowerCase() != 'null') {
      await p.setString(keyReferrerCode, referrerCode);
    }
    if (data['is_new_user'] != null) {
      await p.setBool(keyIsNewUser, data['is_new_user'] == true);
    }
    if (data['device_id'] != null && '${data['device_id']}'.isNotEmpty) {
      await p.setString(keyDeviceId, '${data['device_id']}');
    }
    final fToken = data['f_token']?.toString() ?? '';
    if (fToken.isNotEmpty) {
      await p.setString(keyFToken, fToken);
      await p.setString(keyToken, fToken);
    }
  }

  /// Saves fields returned by OTP Verification (`type: 1002`) into [SharedPreferences].
  static Future<void> saveOtpVerifyResponse(Map<String, dynamic> data) async {
    final p = await prefs;
    final parsedUserId = int.tryParse('${data['user_id']}');
    if (parsedUserId != null) {
      await p.setInt(keyUserId, parsedUserId);
    }
    if (data['cid'] != null && '${data['cid']}'.isNotEmpty) {
      await p.setString(keyCid, '${data['cid']}');
    }
    if (data['mobile'] != null) {
      await p.setString(keyMobile, '${data['mobile']}');
    }
    await _saveLedCatIfValid(p, data['led_cat'], clearIfInvalid: false);
    final referCode = (data['refer_code'] ?? '').toString().trim();
    if (referCode.isNotEmpty && referCode.toLowerCase() != 'null') {
      await p.setString(keyReferCode, referCode);
    }
    final token = data['token']?.toString() ?? '';
    if (token.isNotEmpty) {
      await p.setString(keyToken, token);
      await p.setString(keyFToken, token);
    }
    await p.setBool(keyIsLoggedIn, true);
  }

  static Future<void> clearSession() async {
    final p = await prefs;
    await p.remove(keyToken);
    await p.remove(keyFToken);
    await p.remove(keyUserId);
    await p.remove(keyCompName);
    await p.remove(keyMobile);
    await p.remove(keyLedCat);
    await p.remove(keyReferCode);
    await p.remove(keyReferrerCode);
    await p.remove(keyIsNewUser);
    await p.remove(keyIsLoggedIn);
    await p.remove(keyCompanyDashboardReached);
    await p.remove(keyJoinChitHomeReached);
  }

  static Future<void> _saveLedCatIfValid(
    SharedPreferences p,
    dynamic rawLedCat, {
    bool clearIfInvalid = false,
  }) async {
    final parsed = rawLedCat == null ? null : int.tryParse('$rawLedCat');
    if (parsed != null && parsed > 0) {
      await p.setInt(keyLedCat, parsed);
    } else if (clearIfInvalid) {
      await p.remove(keyLedCat);
    }
  }
}
