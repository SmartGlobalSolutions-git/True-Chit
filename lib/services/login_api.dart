import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sms_autofill/sms_autofill.dart';
import 'app_session_service.dart';

class LoginApi {
  LoginApi._();

  /// Step 1: Login / Send OTP (`type: 1001`)
  /// Uses centralized `api_url`, `cid`, real-time `lt`/`ln`, real `device_id`,
  /// and `token` from [SharedPreferences]. Saves returned `f_token`, `led_cat`,
  /// and user data back into [SharedPreferences].
  /// [sType]: `1` = SMS, `2` = WhatsApp.
  static Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    String? referrerCode,
    int? ledCat,
    int sType = 1,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final deviceId = await AppSessionService.getDeviceId();
      final token = await AppSessionService.getToken();
      final trimmedMobile = mobile.trim();

      String appSignature = '';
      if (sType == 1) {
        try {
          if (!kIsWeb && Platform.isAndroid) {
            appSignature = await SmsAutoFill()
                .getAppSignature
                .timeout(const Duration(seconds: 2), onTimeout: () => '');
          }
        } catch (_) {
          // Ignore app signature lookup on unsupported platforms
        }
      }

      // Use cached real-time coordinates or fast non-prompting fallback ('11')
      final location = await AppSessionService.getLocationOrDefault();
      final lt = location['lt'] ?? AppSessionService.defaultLt;
      final ln = location['ln'] ?? AppSessionService.defaultLn;

      final requestBody = <String, String>{
        'type': '1001',
        'cid': cid,
        'mobile': trimmedMobile,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'token': token,
        'referrer_code': referrerCode?.trim() ?? '',
        if (ledCat != null && ledCat > 0) 'led_cat': '$ledCat',
        's_type': '$sType',
        'app_signature': appSignature,
      };

      final decoded = await _postForm(
        tag: '1001',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'error_msg',
        networkErrorMessage:
            'Unable to connect. Please check your internet connection.',
      );

      final hasError = decoded['error'] == true || decoded['error'] == 'true';
      if (!hasError) {
        await AppSessionService.saveLoginResponse(decoded);
      }

      return decoded;
    } catch (e) {
      debugPrint('LoginApi (1001) Exception: $e');
      return {
        'error': true,
        'error_msg': 'Unable to connect. Please check your internet connection.',
      };
    }
  }

  /// Step 2: Verify OTP (`type: 1002`)
  /// Uses centralized `api_url`, `cid`, `lt`, `ln`, `device_id`, and the `token`
  /// (`f_token`) stored in [SharedPreferences] from Step 1.
  static Future<Map<String, dynamic>> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final deviceId = await AppSessionService.getDeviceId();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final token = await AppSessionService.getToken();

      final requestBody = <String, String>{
        'type': '1002',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'otp': otp.trim(),
        'mobile': mobile.trim(),
        'token': token,
      };

      final decoded = await _postForm(
        tag: '1002',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'message',
        networkErrorMessage:
            'Unable to verify OTP. Please check your internet connection.',
      );

      final hasError = decoded['error'] == true || decoded['error'] == 'true';
      if (!hasError) {
        await AppSessionService.saveOtpVerifyResponse(decoded);
        unawaited(updateFcmToken());
      }

      return decoded;
    } catch (e) {
      debugPrint('LoginApi (1002) Exception: $e');
      return {
        'error': true,
        'message': 'Unable to verify OTP. Please check your internet connection.',
      };
    }
  }

  /// Step 3: Select Category (`type: 1023`)
  /// Submits the user's selected `led_cat` (`1` = Company, `2` = Join Chit)
  /// along with `user_id` and `f_token`. Updates [SharedPreferences] on success.
  static Future<Map<String, dynamic>> selectCategory({
    required int ledCat,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();
      final userId = await AppSessionService.getUserId();
      final fToken = await AppSessionService.getFToken();

      final requestBody = <String, String>{
        'type': '1023',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'user_id': '${userId ?? ''}',
        'led_cat': '$ledCat',
        'f_token': fToken,
      };

      final decoded = await _postForm(
        tag: '1023',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'error_msg',
        networkErrorMessage:
            'Unable to update category. Please check your internet connection.',
      );

      final hasError = decoded['error'] == true || decoded['error'] == 'true';
      if (!hasError) {
        final parsedCat = int.tryParse('${decoded['led_cat']}') ?? ledCat;
        await AppSessionService.setLedCat(parsedCat);
      }

      return decoded;
    } catch (e) {
      debugPrint('LoginApi (1023) Exception: $e');
      return {
        'error': true,
        'error_msg':
            'Unable to update category. Please check your internet connection.',
      };
    }
  }

  /// Step 4: Logout (`type: 1012`)
  /// Uses centralized `api_url`, `cid`, `lt`, `ln`, `device_id`, `led_id`
  /// (`user_id`), and `token`. Clears session in [SharedPreferences] on success.
  static Future<Map<String, dynamic>> logout() async {
    return _postSessionAction(
      type: '1012',
      includeToken: true,
      fallbackErrorMessage: 'Unable to logout. Please check your internet connection.',
    );
  }

  /// Step 4: Delete Account (`type: 1013`)
  /// Uses centralized `api_url`, `cid`, `lt`, `ln`, `device_id`, and `led_id`
  /// (`user_id`). Clears session in [SharedPreferences] on success.
  static Future<Map<String, dynamic>> deleteAccount() async {
    return _postSessionAction(
      type: '1013',
      includeToken: false,
      fallbackErrorMessage:
          'Unable to delete account. Please check your internet connection.',
    );
  }

  /// Fetch Referral Summary & Referred Users (`type: 1024`).
  static Future<Map<String, dynamic>> fetchReferrals() async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();
      final userId = await AppSessionService.getUserId();

      final requestBody = <String, String>{
        'type': '1024',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'user_id': '${userId ?? ''}',
      };

      return _postForm(
        tag: '1024',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'error_msg',
        networkErrorMessage:
            'Unable to load referral details. Please check your internet connection.',
      );
    } catch (e) {
      debugPrint('LoginApi (1024) Exception: $e');
      return {
        'error': true,
        'error_msg':
            'Unable to load referral details. Please check your internet connection.',
      };
    }
  }

  /// Fetch My Coins / Wallet Balance (`type: 1025`).
  static Future<Map<String, dynamic>> fetchMyCoins() async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();
      final userId = await AppSessionService.getUserId();

      final requestBody = <String, String>{
        'type': '1025',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'user_id': '${userId ?? ''}',
      };

      return _postForm(
        tag: '1025',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'error_msg',
        networkErrorMessage:
            'Unable to load coin balance. Please check your internet connection.',
      );
    } catch (e) {
      debugPrint('LoginApi (1025) Exception: $e');
      return {
        'error': true,
        'error_msg':
            'Unable to load coin balance. Please check your internet connection.',
      };
    }
  }

  /// Update User Referral Code (`type: 1026`).
  static Future<Map<String, dynamic>> updateReferralCode({
    required String referralCode,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();
      final userId = await AppSessionService.getUserId();
      final cleanedCode = referralCode.trim().toUpperCase();

      final requestBody = <String, String>{
        'type': '1026',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'user_id': '${userId ?? ''}',
        'referral_code': cleanedCode,
      };

      final decoded = await _postForm(
        tag: '1026',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'message',
        networkErrorMessage:
            'Unable to update referral code. Please check your internet connection.',
      );

      final hasError = decoded['error'] == true ||
          decoded['error'] == 'true' ||
          decoded['status'] == false ||
          decoded['status'] == 'false';
      if (!hasError) {
        final updatedCode =
            (decoded['refer_code'] ?? cleanedCode).toString().trim();
        if (updatedCode.isNotEmpty && updatedCode.toLowerCase() != 'null') {
          await AppSessionService.setReferCode(updatedCode);
        }
      }

      return decoded;
    } catch (e) {
      debugPrint('LoginApi (1026) Exception: $e');
      return {
        'error': true,
        'status': false,
        'message':
            'Unable to update referral code. Please check your internet connection.',
      };
    }
  }

  /// Update user's Firebase Cloud Messaging token (`type: 1027`).
  static Future<Map<String, dynamic>> updateFcmToken({String? fcmToken}) async {
    try {
      final isLoggedIn = await AppSessionService.isLoggedIn();
      final userId = await AppSessionService.getUserId();
      final resolvedToken =
          (fcmToken ?? await AppSessionService.getFcmToken()).trim();

      if (!isLoggedIn ||
          userId == null ||
          userId <= 0 ||
          resolvedToken.isEmpty) {
        return {
          'status': false,
          'skipped': true,
        };
      }

      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final location = await AppSessionService.getLocationOrDefault();
      final lt = location['lt'] ?? AppSessionService.defaultLt;
      final ln = location['ln'] ?? AppSessionService.defaultLn;
      final deviceId = await AppSessionService.getDeviceId();

      final requestBody = <String, String>{
        'type': '1027',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'user_id': '$userId',
        'fcm_token': resolvedToken,
      };

      return _postForm(
        tag: '1027',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'message',
        networkErrorMessage:
            'Unable to update FCM token. Please check your internet connection.',
        timeout: const Duration(seconds: 12),
      );
    } catch (e) {
      debugPrint('LoginApi (1027) Exception: $e');
      return {
        'error': true,
        'status': false,
        'message':
            'Unable to update FCM token. Please check your internet connection.',
      };
    }
  }

  /// Check whether a mobile number is newly registered (`type: 1028`).
  static Future<Map<String, dynamic>> checkMobileRegistration({
    required String mobileNo,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final location = await AppSessionService.getLocationOrDefault();
      final lt = location['lt'] ?? AppSessionService.defaultLt;
      final ln = location['ln'] ?? AppSessionService.defaultLn;
      final deviceId = await AppSessionService.getDeviceId();
      final trimmedMobile = mobileNo.trim();

      final requestBody = <String, String>{
        'type': '1028',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'mobile_no': trimmedMobile,
      };

      return _postForm(
        tag: '1028',
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'message',
        networkErrorMessage:
            'Unable to verify mobile number. Please check your internet connection.',
        timeout: const Duration(seconds: 12),
      );
    } catch (e) {
      debugPrint('LoginApi (1028) Exception: $e');
      return {
        'error': true,
        'message':
            'Unable to verify mobile number. Please check your internet connection.',
      };
    }
  }

  static Future<Map<String, dynamic>> _postSessionAction({
    required String type,
    required bool includeToken,
    required String fallbackErrorMessage,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();
      final userId = await AppSessionService.getUserId();

      final requestBody = <String, String>{
        'type': type,
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'led_id': '${userId ?? ''}',
        if (includeToken) 'token': await AppSessionService.getToken(),
      };

      final decoded = await _postForm(
        tag: type,
        apiUrl: apiUrl,
        requestBody: requestBody,
        errorKey: 'error_msg',
        networkErrorMessage: fallbackErrorMessage,
        timeout: const Duration(seconds: 15),
      );

      final hasError = decoded['error'] == true || decoded['error'] == 'true';
      if (!hasError) {
        await AppSessionService.clearSession();
      }

      return decoded;
    } catch (e) {
      debugPrint('LoginApi ($type) Exception: $e');
      return {
        'error': true,
        'error_msg': fallbackErrorMessage,
      };
    }
  }

  static Future<Map<String, dynamic>> _postForm({
    required String tag,
    required String apiUrl,
    required Map<String, String> requestBody,
    required String errorKey,
    required String networkErrorMessage,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    debugPrint('LoginApi ($tag) Request: $requestBody');
    final uri = Uri.parse(apiUrl);
    final maxAttempts = kIsWeb ? 1 : 2;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await http
            .post(uri, body: requestBody)
            .timeout(timeout);

        debugPrint('LoginApi ($tag) Status: ${response.statusCode}');
        debugPrint('LoginApi ($tag) Response: ${response.body}');

        if (response.statusCode != 200) {
          return {
            'error': true,
            errorKey: 'Server error (${response.statusCode}). Please try again.',
          };
        }

        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          return {
            'error': true,
            errorKey: 'Invalid response from server. Please try again later.',
          };
        }

        return decoded;
      } on FormatException catch (e) {
        debugPrint('LoginApi ($tag) Invalid JSON Response: $e');
        return {
          'error': true,
          errorKey: 'Server error occurred. Please try again later.',
        };
      } catch (e) {
        debugPrint('LoginApi ($tag) Exception (attempt $attempt): $e');
        if (attempt < maxAttempts) {
          await Future.delayed(const Duration(milliseconds: 400));
          continue;
        }
        return {
          'error': true,
          errorKey: networkErrorMessage,
        };
      }
    }

    return {
      'error': true,
      errorKey: networkErrorMessage,
    };
  }
}
