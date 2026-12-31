import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'app_session_service.dart';

class TermsApi {
  TermsApi._();

  /// Fetches Terms & Conditions (`type: 1008`) from the backend.
  static Future<Map<String, dynamic>> fetchTerms() => fetchDocument('1008');

  /// Fetches Privacy Policy (`type: 1010`) from the backend.
  static Future<Map<String, dynamic>> fetchPrivacyPolicy() =>
      fetchDocument('1010');

  /// Fetches About Us (`type: 1011`) from the backend.
  static Future<Map<String, dynamic>> fetchAboutUs() => fetchDocument('1011');

  /// Fetches Help & Support (`type: 1014`) from the backend.
  static Future<Map<String, dynamic>> fetchHelpSupport() =>
      fetchDocument('1014');

  /// Fetches a legal/info document (`type: 1008`, `1010`, `1011`, or `1014`) using centralized
  /// `api_url`, `cid`, `lt`, `ln`, and `device_id`.
  static Future<Map<String, dynamic>> fetchDocument(String type) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();

      final requestBody = <String, String>{
        'type': type,
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
      };

      debugPrint('TermsApi ($type) Request: $requestBody');

      final response = await http
          .post(Uri.parse(apiUrl), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint('TermsApi ($type) Status: ${response.statusCode}');
      debugPrint('TermsApi ($type) Response: ${response.body}');

      if (response.statusCode != 200) {
        return {
          'error': true,
          'message': 'Server error (${response.statusCode}). Please try again.',
        };
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return {
          'error': true,
          'message': 'Invalid response format from server.',
        };
      }

      return decoded;
    } on FormatException catch (e) {
      debugPrint('TermsApi ($type) Invalid JSON: $e');
      return {
        'error': true,
        'message': 'Server error occurred. Please try again later.',
      };
    } catch (e) {
      debugPrint('TermsApi ($type) Exception: $e');
      return {
        'error': true,
        'message':
            'Unable to load content. Please check your internet connection.',
      };
    }
  }
}
