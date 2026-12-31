import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'app_session_service.dart';

class VersionApi {
  VersionApi._();

  static const MethodChannel _launcherChannel = MethodChannel(
    'com.truechit.app/launcher',
  );

  /// Checks app version status (`type: 1003`) using centralized `api_url`,
  /// `cid`, `lt`, `ln`, `device_id`, and `version`.
  static Future<Map<String, dynamic>> checkVersion({String? version}) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();
      final appVersion = (version != null && version.trim().isNotEmpty)
          ? version.trim()
          : await AppSessionService.getAppVersion();

      final requestBody = <String, String>{
        'type': '1003',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'version': appVersion,
      };

      debugPrint('VersionApi (1003) Request: $requestBody');

      final uri = Uri.parse(apiUrl);
      final maxAttempts = kIsWeb ? 1 : 2;

      for (var attempt = 1; attempt <= maxAttempts; attempt++) {
        try {
          final response = await http
              .post(uri, body: requestBody)
              .timeout(const Duration(seconds: 15));

          debugPrint('VersionApi (1003) Status: ${response.statusCode}');
          debugPrint('VersionApi (1003) Response: ${response.body}');

          if (response.statusCode != 200) {
            return {
              'error': true,
              'update_required': false,
              'message':
                  'Server error (${response.statusCode}). Please try again.',
            };
          }

          final decoded = jsonDecode(response.body);
          if (decoded is! Map<String, dynamic>) {
            return {
              'error': true,
              'update_required': false,
              'message': 'Invalid response format from server.',
            };
          }

          return decoded;
        } on FormatException catch (e) {
          debugPrint('VersionApi (1003) Invalid JSON Response: $e');
          return {
            'error': true,
            'update_required': false,
            'message': 'Server error occurred. Please try again later.',
          };
        } catch (e) {
          debugPrint('VersionApi (1003) Exception (attempt $attempt): $e');
          if (attempt < maxAttempts) {
            await Future.delayed(const Duration(milliseconds: 400));
            continue;
          }
          return {
            'error': true,
            'update_required': false,
            'message':
                'Unable to check app version. Please check your internet connection.',
          };
        }
      }

      return {
        'error': true,
        'update_required': false,
        'message':
            'Unable to check app version. Please check your internet connection.',
      };
    } catch (e) {
      debugPrint('VersionApi (1003) Exception: $e');
      return {
        'error': true,
        'update_required': false,
        'message':
            'Unable to check app version. Please check your internet connection.',
      };
    }
  }

  /// Returns true when the API response indicates an app update is required.
  static bool isUpdateRequired(Map<String, dynamic> response) {
    final hasError = response['error'] == true || response['error'] == 'true';
    if (hasError) return false;

    if (response.containsKey('update_required') &&
        response['update_required'] != null) {
      final raw = response['update_required'];
      return raw == true || raw == 'true' || raw == 1 || raw == '1';
    }

    final status = response['status']?.toString().trim().toLowerCase() ?? '';
    return status == 'update_required';
  }

  /// Opens the Play Store / download URL via native platform channel.
  static Future<bool> openDownloadUrl(String url) async {
    final trimmedUrl = url.trim();
    if (trimmedUrl.isEmpty) return false;

    try {
      final launched = await _launcherChannel.invokeMethod<bool>(
        'openUrl',
        <String, String>{'url': trimmedUrl},
      );
      return launched ?? false;
    } catch (e) {
      debugPrint('VersionApi openDownloadUrl error: $e');
      return false;
    }
  }
}
