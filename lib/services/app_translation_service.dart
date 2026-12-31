import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'app_session_service.dart';

typedef TranslateTextFn = Future<String> Function(String text);
typedef IsModelDownloadedFn = Future<bool> Function(String bcpCode);
typedef DownloadModelFn = Future<bool> Function(String bcpCode);

/// Manages app-wide language selection (`en` / `ta`) and on-device
/// English -> Tamil translation powered by Google ML Kit Translation.
class AppTranslationService extends ChangeNotifier {
  AppTranslationService._();

  static final AppTranslationService instance = AppTranslationService._();

  static const String langEnglish = 'en';
  static const String langTamil = 'ta';
  static const String keyAppLanguage = 'app_language';
  static const String keyTaCache = 'ta_translation_cache';
  static const int _maxCacheEntries = 2500;
  static const double tamilFontScale = 0.84;

  static final RegExp _asciiLetterPattern = RegExp(r'[a-zA-Z]');
  static final RegExp tamilCharPattern = RegExp(r'[\u0B80-\u0BFF]');
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _versionPattern = RegExp(r'^v?\d+(\.\d+)+(\+\d+)?$');

  static const Set<String> _untouchedLiterals = {
    'TrueChit',
    'True Chit',
    'English',
    'Tamil (தமிழ்)',
    'தமிழ்',
  };

  String _languageCode = langEnglish;
  bool _isInitialized = false;
  bool _isModelReady = false;
  bool _isDownloadingModel = false;
  String? _lastError;

  OnDeviceTranslator? _translator;
  OnDeviceTranslatorModelManager? _modelManager;

  // Test overrides
  TranslateTextFn? _testTranslateFn;
  IsModelDownloadedFn? _testIsModelDownloadedFn;
  DownloadModelFn? _testDownloadModelFn;

  final Map<String, String> _taCache = <String, String>{};
  final Set<String> _pendingQueue = <String>{};
  final Map<String, Future<String>> _inFlight = <String, Future<String>>{};

  Timer? _batchTimer;
  Timer? _persistTimer;
  bool _isFlushingQueue = false;

  String get languageCode => _languageCode;
  bool get isTamil => _languageCode == langTamil;
  bool get isModelReady => _isModelReady;
  bool get isDownloadingModel => _isDownloadingModel;
  String? get lastError => _lastError;
  Locale get locale => Locale(_languageCode);
  String get currentLanguageDisplayName => isTamil ? 'தமிழ்' : 'English';

  double scaledFontSize(double fontSize) =>
      isTamil ? fontSize * tamilFontScale : fontSize;

  bool get _supportsNativeMlKit =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @visibleForTesting
  void configureForTesting({
    TranslateTextFn? translateFn,
    IsModelDownloadedFn? isModelDownloadedFn,
    DownloadModelFn? downloadModelFn,
  }) {
    _testTranslateFn = translateFn;
    _testIsModelDownloadedFn = isModelDownloadedFn;
    _testDownloadModelFn = downloadModelFn;
  }

  @visibleForTesting
  void resetForTesting() {
    _batchTimer?.cancel();
    _persistTimer?.cancel();
    _batchTimer = null;
    _persistTimer = null;
    _isFlushingQueue = false;
    _languageCode = langEnglish;
    _isInitialized = false;
    _isModelReady = false;
    _isDownloadingModel = false;
    _lastError = null;
    _taCache.clear();
    _pendingQueue.clear();
    _inFlight.clear();
    _testTranslateFn = null;
    _testIsModelDownloadedFn = null;
    _testDownloadModelFn = null;
    _translator = null;
    _modelManager = null;
  }

  /// Loads saved language and cached Tamil translations from [SharedPreferences].
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final SharedPreferences prefs = await AppSessionService.prefs;
      final savedLang = prefs.getString(keyAppLanguage);
      if (savedLang == langTamil || savedLang == langEnglish) {
        _languageCode = savedLang!;
      }

      final rawCache = prefs.getString(keyTaCache);
      if (rawCache != null && rawCache.isNotEmpty) {
        final decoded = jsonDecode(rawCache);
        if (decoded is Map) {
          decoded.forEach((key, value) {
            if (key is String && value is String && key.isNotEmpty) {
              _taCache[key] = value;
            }
          });
        }
      }
    } catch (_) {
      // Fall back to default English state if preferences read fails.
    }

    if (isTamil) {
      unawaited(ensureTamilModelReady(downloadIfMissing: true));
    }
  }

  OnDeviceTranslator _ensureTranslator() {
    return _translator ??= OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.tamil,
    );
  }

  OnDeviceTranslatorModelManager _ensureModelManager() {
    return _modelManager ??= OnDeviceTranslatorModelManager();
  }

  Future<bool> _checkModelDownloaded(String bcpCode) async {
    final testFn = _testIsModelDownloadedFn;
    if (testFn != null) return testFn(bcpCode);
    return _ensureModelManager().isModelDownloaded(bcpCode);
  }

  Future<bool> _downloadModel(String bcpCode) async {
    final testFn = _testDownloadModelFn;
    if (testFn != null) return testFn(bcpCode);
    return _ensureModelManager().downloadModel(bcpCode, isWifiRequired: false);
  }

  Future<String> _nativeTranslate(String text) async {
    final testFn = _testTranslateFn;
    if (testFn != null) return testFn(text);
    if (_supportsNativeMlKit) {
      try {
        return await _ensureTranslator().translateText(text);
      } catch (_) {
        // Fall back to web translation if native ML Kit fails
      }
    }
    return _translateViaWebApi(text);
  }

  Future<String> _translateViaWebApi(String text) async {
    try {
      final googleUri = Uri.https(
        'translate.googleapis.com',
        '/translate_a/single',
        <String, String>{
          'client': 'gtx',
          'sl': 'en',
          'tl': 'ta',
          'dt': 't',
          'q': text,
        },
      );
      final response =
          await http.get(googleUri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List && decoded.isNotEmpty && decoded[0] is List) {
          final buffer = StringBuffer();
          for (final segment in decoded[0] as List) {
            if (segment is List && segment.isNotEmpty && segment[0] != null) {
              buffer.write(segment[0].toString());
            }
          }
          final result = buffer.toString().trim();
          if (result.isNotEmpty) return result;
        }
      }
    } catch (_) {
      // Fall back to CORS-enabled MyMemory translation API
    }

    try {
      final myMemoryUri = Uri.https(
        'api.mymemory.translated.net',
        '/get',
        <String, String>{
          'q': text,
          'langpair': 'en|ta',
        },
      );
      final response =
          await http.get(myMemoryUri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          final responseData = decoded['responseData'];
          if (responseData is Map) {
            final translated =
                (responseData['translatedText'] ?? '').toString().trim();
            if (translated.isNotEmpty &&
                !translated.toUpperCase().contains('MYMEMORY WARNING')) {
              return translated;
            }
          }
        }
      }
    } catch (_) {}

    return text;
  }

  /// Ensures ML Kit English & Tamil on-device translation models are available
  /// on Android/iOS, or enables online translation on Web/desktop.
  Future<bool> ensureTamilModelReady({bool downloadIfMissing = true}) async {
    if (_isModelReady) return true;
    _lastError = null;

    // On Web / desktop (unless overridden in tests), native ML Kit channels
    // are unavailable, so use web translation directly.
    if (!_supportsNativeMlKit && _testIsModelDownloadedFn == null) {
      _isModelReady = true;
      return true;
    }

    try {
      if (_testTranslateFn == null) {
        _ensureTranslator();
      }
      final enCode = TranslateLanguage.english.bcpCode;
      final taCode = TranslateLanguage.tamil.bcpCode;

      bool enReady = await _checkModelDownloaded(enCode);
      bool taReady = await _checkModelDownloaded(taCode);

      if ((!enReady || !taReady) && downloadIfMissing) {
        _isDownloadingModel = true;
        notifyListeners();
        try {
          if (!enReady) {
            enReady = await _downloadModel(enCode);
          }
          if (!taReady) {
            taReady = await _downloadModel(taCode);
          }
        } finally {
          _isDownloadingModel = false;
        }
      }

      _isModelReady = enReady && taReady;
      if (!_isModelReady) {
        _lastError =
            'Unable to download Tamil translation model. Please check your internet connection.';
      }
      return _isModelReady;
    } catch (e) {
      _isDownloadingModel = false;
      _isModelReady = false;
      _lastError =
          'Tamil ML Kit translation is unavailable on this device or requires internet to download the model.';
      return false;
    }
  }

  /// Switches the active app language (`en` or `ta`).
  /// When switching to Tamil, ensures the ML Kit model is downloaded,
  /// optionally pre-translates [preloadTexts], persists the preference,
  /// and notifies listeners across the app.
  Future<bool> setLanguage(
    String code, {
    Iterable<String> preloadTexts = const <String>[],
  }) async {
    _lastError = null;

    if (code == langEnglish) {
      _languageCode = langEnglish;
      _pendingQueue.clear();
      await _saveLanguagePreference(langEnglish);
      notifyListeners();
      return true;
    }

    if (code != langTamil) return false;

    final ready = await ensureTamilModelReady(downloadIfMissing: true);
    if (!ready) {
      notifyListeners();
      return false;
    }

    if (preloadTexts.isNotEmpty) {
      await preTranslate(preloadTexts);
    }

    _languageCode = langTamil;
    await _saveLanguagePreference(langTamil);
    notifyListeners();
    return true;
  }

  Future<void> _saveLanguagePreference(String code) async {
    try {
      final prefs = await AppSessionService.prefs;
      await prefs.setString(keyAppLanguage, code);
    } catch (_) {}
  }

  /// Returns `true` when [text] does not need translation (numbers, URLs, etc.).
  bool shouldSkipTranslation(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return true;
    if (_untouchedLiterals.contains(trimmed)) return true;
    if (tamilCharPattern.hasMatch(trimmed)) return true;
    if (!_asciiLetterPattern.hasMatch(trimmed)) return true;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return true;
    }
    if (_emailPattern.hasMatch(trimmed)) return true;
    if (_versionPattern.hasMatch(trimmed)) return true;
    return false;
  }

  /// Synchronous translation lookup for widget `build` methods.
  /// Returns cached Tamil immediately when available, or returns [text] and
  /// queues an asynchronous ML Kit translation batch that triggers a rebuild.
  String tr(String text) {
    if (!isTamil || shouldSkipTranslation(text)) {
      return text;
    }

    final cached = _taCache[text];
    if (cached != null) {
      return cached;
    }

    if (_pendingQueue.add(text)) {
      _scheduleBatchFlush();
    }
    return text;
  }

  /// Immediately translates [text] using ML Kit when Tamil is active.
  /// Ideal for SnackBars, dialogs, or imperative messages.
  Future<String> translateNow(String text) async {
    if (!isTamil || shouldSkipTranslation(text)) {
      return text;
    }

    final cached = _taCache[text];
    if (cached != null) {
      return cached;
    }

    final existing = _inFlight[text];
    if (existing != null) {
      return existing;
    }

    final ready = await ensureTamilModelReady(downloadIfMissing: true);
    if (!ready) return text;

    final future = _translateAndCache(text);
    _inFlight[text] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(text);
    }
  }

  /// Pre-translates a collection of strings via ML Kit and caches them.
  Future<void> preTranslate(Iterable<String> texts) async {
    final ready = await ensureTamilModelReady(downloadIfMissing: true);
    if (!ready) return;

    final toTranslate = texts
        .where((t) => !shouldSkipTranslation(t) && !_taCache.containsKey(t))
        .toSet()
        .toList();
    if (toTranslate.isEmpty) return;

    bool changed = false;
    const int chunkSize = 6;
    for (int i = 0; i < toTranslate.length; i += chunkSize) {
      final end =
          (i + chunkSize < toTranslate.length) ? i + chunkSize : toTranslate.length;
      final chunk = toTranslate.sublist(i, end);
      final results = await Future.wait(chunk.map(_translateAndCache));
      for (int j = 0; j < chunk.length; j++) {
        if (results[j] != chunk[j]) {
          changed = true;
        }
      }
    }

    if (changed) {
      _schedulePersistCache();
    }
  }

  void _scheduleBatchFlush() {
    if (_batchTimer?.isActive ?? false) return;
    _batchTimer = Timer(const Duration(milliseconds: 60), _flushPendingQueue);
  }

  Future<void> _flushPendingQueue() async {
    if (_isFlushingQueue || !isTamil || _pendingQueue.isEmpty) return;
    _isFlushingQueue = true;

    try {
      final ready = await ensureTamilModelReady(downloadIfMissing: false);
      if (!ready) {
        _pendingQueue.clear();
        return;
      }

      const int batchLimit = 30;
      const int chunkSize = 6;
      final batch = _pendingQueue.take(batchLimit).toList(growable: false);
      _pendingQueue.removeAll(batch);

      bool anyUpdated = false;
      for (int i = 0; i < batch.length; i += chunkSize) {
        if (!isTamil) break;
        final end = (i + chunkSize < batch.length) ? i + chunkSize : batch.length;
        final chunk = batch
            .sublist(i, end)
            .where((item) => !_taCache.containsKey(item))
            .toList(growable: false);
        if (chunk.isEmpty) continue;
        final results = await Future.wait(chunk.map(_translateAndCache));
        for (int j = 0; j < chunk.length; j++) {
          if (results[j] != chunk[j]) {
            anyUpdated = true;
          }
        }
      }

      if (anyUpdated) {
        _schedulePersistCache();
        if (isTamil) {
          notifyListeners();
        }
      }
    } finally {
      _isFlushingQueue = false;
      if (isTamil && _pendingQueue.isNotEmpty) {
        _scheduleBatchFlush();
      }
    }
  }

  Future<String> _translateAndCache(String source) async {
    try {
      final translated = (await _nativeTranslate(source)).trim();
      final value = translated.isNotEmpty ? translated : source;
      _putCacheEntry(source, value);
      return value;
    } catch (_) {
      // Cache original on failure to prevent infinite retry loops in build.
      _putCacheEntry(source, source);
      return source;
    }
  }

  void _putCacheEntry(String key, String value) {
    if (_taCache.length >= _maxCacheEntries && !_taCache.containsKey(key)) {
      _taCache.remove(_taCache.keys.first);
    }
    _taCache[key] = value;
  }

  void _schedulePersistCache() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final prefs = await AppSessionService.prefs;
        final persistable = <String, String>{};
        _taCache.forEach((key, value) {
          if (value != key) {
            persistable[key] = value;
          }
        });
        await prefs.setString(keyTaCache, jsonEncode(persistable));
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _batchTimer?.cancel();
    _persistTimer?.cancel();
    _translator?.close();
    super.dispose();
  }
}
