import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' show XFile;
import 'app_session_service.dart';

class CommonFormApi {
  CommonFormApi._();

  static const String formMain = 'sm_main_form_1001';

  /// Resolves a stored media filename/path into an absolute URL when possible.
  static String? resolveMediaUrl(String? rawValue) {
    if (rawValue == null) return null;
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final apiUri = Uri.parse(AppSessionService.defaultApiUrl);
    final baseOrigin = '${apiUri.scheme}://${apiUri.host}';
    if (trimmed.startsWith('/')) {
      return '$baseOrigin$trimmed';
    }
    if (trimmed.startsWith('ai/')) {
      return '$baseOrigin/$trimmed';
    }
    return '$baseOrigin/ai/$trimmed';
  }

  /// Extracts a readable filename from a URL or local path.
  static String extractFileName(String pathOrUrl, {String fallback = 'file'}) {
    final trimmed = pathOrUrl.trim();
    if (trimmed.isEmpty) return fallback;
    final normalized = trimmed.replaceAll('\\', '/');
    final segments = normalized.split('/');
    final last = segments.isNotEmpty ? segments.last : trimmed;
    return last.isNotEmpty ? last : fallback;
  }

  /// Parses single or multiple stored media references (List, JSON array string,
  /// comma-separated paths, or single string) into clean non-empty raw strings.
  static List<String> parseMediaValues(dynamic rawValue) {
    if (rawValue == null) return const [];
    if (rawValue is List) {
      return rawValue
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty && s.toLowerCase() != 'null')
          .toList();
    }
    final trimmed = rawValue.toString().trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return const [];

    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return decoded
              .map((e) => e?.toString().trim() ?? '')
              .where((s) => s.isNotEmpty && s.toLowerCase() != 'null')
              .toList();
        }
      } catch (_) {}
    }

    if (trimmed.contains(',') && !trimmed.startsWith('data:')) {
      return trimmed
          .split(',')
          .map((e) => e.trim())
          .where((s) => s.isNotEmpty && s.toLowerCase() != 'null')
          .toList();
    }

    return [trimmed];
  }

  /// Resolves one or more stored media values into absolute URLs.
  static List<String> parseMediaUrls(dynamic rawValue) {
    final values = parseMediaValues(rawValue);
    final urls = <String>[];
    for (final val in values) {
      final resolved = resolveMediaUrl(val);
      if (resolved != null && resolved.isNotEmpty) {
        urls.add(resolved);
      }
    }
    return urls;
  }

  /// Common Select API (`type: 1004`).
  static Future<Map<String, dynamic>> select({
    String form = formMain,
    String selectFields = '*',
    required String where,
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();

      final requestBody = <String, String>{
        'type': '1004',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        'form': form,
        'select': selectFields,
        'where': where,
      };

      debugPrint('CommonFormApi (1004) Request: $requestBody');

      final response = await http
          .post(Uri.parse(apiUrl), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint('CommonFormApi (1004) Status: ${response.statusCode}');
      debugPrint('CommonFormApi (1004) Response: ${response.body}');

      return _parseJsonResponse(response);
    } on FormatException catch (e) {
      debugPrint('CommonFormApi (1004) Invalid JSON: $e');
      return {
        'error': true,
        'message': 'Server error occurred. Please try again later.',
      };
    } catch (e) {
      debugPrint('CommonFormApi (1004) Exception: $e');
      return {
        'error': true,
        'message': 'Unable to fetch data. Please check your internet connection.',
      };
    }
  }

  /// Selects the current logged-in user's record from `sm_main_form_1001`.
  static Future<Map<String, dynamic>> selectCurrentUser({
    String form = formMain,
  }) async {
    final mobile = (await AppSessionService.getMobile()).trim();
    final userId = await AppSessionService.getUserId();
    final ledCat = await AppSessionService.getLedCat();

    String where = '';
    if (mobile.isNotEmpty) {
      where = 'mobile_no=$mobile';
    } else if (userId != null && userId > 0) {
      where = 'id=$userId';
    }

    if (where.isEmpty) {
      return {
        'error': true,
        'message': 'No active mobile number or user ID found in session.',
        'record': null,
      };
    }

    final response = await select(form: form, where: where);
    final hasError = response['error'] == true || response['error'] == 'true';
    if (hasError) {
      return {...response, 'record': null};
    }

    final rawData = response['data'];
    if (rawData is! List || rawData.isEmpty) {
      return {...response, 'record': null};
    }

    final rows = rawData.whereType<Map<String, dynamic>>().toList();
    if (rows.isEmpty) {
      return {...response, 'record': null};
    }

    Map<String, dynamic>? matched;
    if (userId != null && userId > 0) {
      for (final row in rows) {
        if (int.tryParse('${row['id']}') == userId) {
          matched = row;
          break;
        }
      }
    }
    if (matched == null && ledCat != null && ledCat > 0) {
      for (final row in rows) {
        if (int.tryParse('${row['led_cat']}') == ledCat) {
          matched = row;
          break;
        }
      }
    }
    matched ??= rows.first;

    return {
      ...response,
      'record': matched,
    };
  }

  /// Fetches a profile user's mobile number by their `led_id` (`type: 1004`).
  static Future<String> fetchUserMobileById(
    String ledId, {
    String form = formMain,
  }) async {
    final cleanId = ledId.trim();
    if (cleanId.isEmpty) return '';

    final response = await select(
      form: form,
      selectFields: 'id,mobile_no,alt_mob_no',
      where: 'id=$cleanId',
    );

    final hasError = response['error'] == true || response['error'] == 'true';
    final rawData = response['data'];
    if (hasError || rawData is! List || rawData.isEmpty) return '';

    final first = rawData.first;
    if (first is! Map) return '';

    final mobile = '${first['mobile_no'] ?? ''}'.trim();
    if (mobile.isNotEmpty && mobile.toLowerCase() != 'null') return mobile;

    final alt = '${first['alt_mob_no'] ?? ''}'.trim();
    if (alt.isNotEmpty && alt.toLowerCase() != 'null') return alt;

    return '';
  }

  /// Fetches a profile user's `name` by their `led_id` (`type: 1004`).
  static Future<String> fetchUserNameById(
    String ledId, {
    String form = formMain,
  }) async {
    final cleanId = ledId.trim();
    if (cleanId.isEmpty) return '';

    final response = await select(
      form: form,
      selectFields: 'id,name',
      where: 'id=$cleanId',
    );

    final hasError = response['error'] == true || response['error'] == 'true';
    final rawData = response['data'];
    if (hasError || rawData is! List || rawData.isEmpty) return '';

    final first = rawData.first;
    if (first is! Map) return '';

    final name = '${first['name'] ?? ''}'.trim();
    if (name.isEmpty || name.toLowerCase() == 'null') return '';

    return name;
  }

  /// Fetches profile names for multiple `led_id` values in parallel (`type: 1004`).
  static Future<Map<String, String>> fetchUserNamesByIds(
    Iterable<String> ledIds, {
    String form = formMain,
  }) async {
    final uniqueIds = ledIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty && id.toLowerCase() != 'null')
        .toSet()
        .toList();
    if (uniqueIds.isEmpty) return const {};

    final entries = await Future.wait(
      uniqueIds.map((id) async {
        final name = await fetchUserNameById(id, form: form);
        return MapEntry(id, name);
      }),
    );

    return {
      for (final entry in entries)
        if (entry.value.isNotEmpty) entry.key: entry.value,
    };
  }

  /// Common Insert API (`type: 1005`), supporting both text fields and image/file uploads.
  static Future<Map<String, dynamic>> insert({
    String form = formMain,
    required Map<String, String> fields,
    Map<String, String?> files = const {},
    Map<String, List<String>> multiFiles = const {},
  }) async {
    return _submitWrite(
      type: '1005',
      form: form,
      fields: fields,
      files: files,
      multiFiles: multiFiles,
    );
  }

  /// Common Update API (`type: 1006`), supporting both text fields and image/file uploads.
  static Future<Map<String, dynamic>> update({
    String form = formMain,
    required String id,
    required Map<String, String> fields,
    Map<String, String?> files = const {},
    Map<String, List<String>> multiFiles = const {},
  }) async {
    return _submitWrite(
      type: '1006',
      form: form,
      fields: {'id': id, ...fields},
      files: files,
      multiFiles: multiFiles,
    );
  }

  /// Profile Update API (`type: 1009`) with multipart support for single or multiple
  /// `logo`, `regis_certificate`, `pan_card`, `aadhar_proof`, and `address_proof` uploads.
  static Future<Map<String, dynamic>> updateProfile({
    required String ledId,
    required Map<String, String> fields,
    Map<String, String?> files = const {},
    Map<String, List<String>> multiFiles = const {},
  }) async {
    final mobileNo = (fields['mobile_no'] ?? '').trim();
    final stateVal = (fields['state'] ?? '').trim();
    final districtVal = (fields['district'] ?? '').trim();
    final cityVal = (fields['city'] ?? '').trim();
    final stateId = int.tryParse(stateVal);
    final districtId = int.tryParse(districtVal);
    final areaId = int.tryParse(cityVal);

    final profileFields = <String, String>{
      'led_id': ledId,
      'user_id': ledId,
      'name': (fields['name'] ?? '').trim(),
      if (mobileNo.isNotEmpty) 'mobile_no': mobileNo,
      'email': (fields['email'] ?? '').trim(),
      'address': (fields['address'] ?? '').trim(),
      'district': districtVal,
      'city': cityVal,
      'state': stateVal,
      if (stateId != null && stateId > 0) 'state_id': '$stateId',
      if (districtId != null && districtId > 0) 'district_id': '$districtId',
      if (areaId != null && areaId > 0) 'area_id': '$areaId',
      'pincode': (fields['pincode'] ?? '').trim(),
      'owner_name': (fields['owner_name'] ?? '').trim(),
      'reg_no': (fields['reg_no'] ?? '').trim(),
      'pan_no': (fields['pan_no'] ?? '').trim().toUpperCase(),
      'aadhar_no': (fields['aadhar_no'] ?? '').trim(),
    };

    return _submitWrite(
      type: '1009',
      form: null,
      fields: profileFields,
      files: files,
      multiFiles: multiFiles,
    );
  }

  /// Updates an existing profile (`type: 1009`) using `led_id` (resolved from
  /// [recordId], `1004` lookup, or saved `user_id`), or inserts (`type: 1005`)
  /// first if no record ID exists yet.
  static Future<Map<String, dynamic>> saveUserForm({
    String form = formMain,
    String? recordId,
    required Map<String, String> fields,
    Map<String, String?> files = const {},
    Map<String, List<String>> multiFiles = const {},
  }) async {
    final sessionMobile = (await AppSessionService.getMobile()).trim();
    final sessionUserId = await AppSessionService.getUserId();

    final mergedFields = Map<String, String>.from(fields);
    if ((mergedFields['mobile_no'] ?? '').trim().isEmpty &&
        sessionMobile.isNotEmpty) {
      mergedFields['mobile_no'] = sessionMobile;
    }

    String? targetId = recordId?.trim();
    if (targetId == null || targetId.isEmpty) {
      final existing = await selectCurrentUser(form: form);
      final record = existing['record'];
      if (record is Map<String, dynamic> && record['id'] != null) {
        targetId = '${record['id']}'.trim();
      } else if (sessionUserId != null && sessionUserId > 0) {
        targetId = '$sessionUserId';
      }
    }

    Map<String, dynamic> result;
    if (targetId != null && targetId.isNotEmpty) {
      result = await updateProfile(
        ledId: targetId,
        fields: mergedFields,
        files: files,
        multiFiles: multiFiles,
      );
    } else {
      mergedFields['uid'] = '${sessionUserId ?? 0}';
      result = await insert(
        form: form,
        fields: mergedFields,
      );
      final insertError = result['error'] == true || result['error'] == 'true';
      final insertedId = '${result['id'] ?? ''}'.trim();
      if (!insertError && insertedId.isNotEmpty) {
        result = await updateProfile(
          ledId: insertedId,
          fields: mergedFields,
          files: files,
          multiFiles: multiFiles,
        );
      }
    }

    final hasError = result['error'] == true ||
        result['error'] == 'true' ||
        result['status'] == false ||
        result['status'] == 'false';
    if (!hasError) {
      await _syncSessionFromSavedFields(mergedFields, result);
    }
    return result;
  }

  static Future<void> _syncSessionFromSavedFields(
    Map<String, String> fields,
    Map<String, dynamic> result,
  ) async {
    final p = await AppSessionService.prefs;
    final name = fields['name']?.trim() ?? '';
    if (name.isNotEmpty) {
      await p.setString(AppSessionService.keyCompName, name);
    }
    final mobile = fields['mobile_no']?.trim() ?? '';
    if (mobile.isNotEmpty) {
      await p.setString(AppSessionService.keyMobile, mobile);
    }
    final parsedId = int.tryParse('${result['id'] ?? ''}');
    if (parsedId != null && parsedId > 0) {
      await p.setInt(AppSessionService.keyUserId, parsedId);
    }
  }

  /// Builds a [http.MultipartFile] from a local path (mobile/desktop) or blob URL (web).
  static Future<http.MultipartFile?> buildMultipartFile(
    String fieldName,
    String? rawPath,
  ) async {
    final path = rawPath?.trim() ?? '';
    if (path.isEmpty) return null;

    if (path.startsWith('data:')) {
      try {
        final uriData = UriData.parse(path);
        final bytes = uriData.contentAsBytes();
        if (bytes.isEmpty) return null;
        final ext = uriData.mimeType.split('/').last;
        return http.MultipartFile.fromBytes(
          fieldName,
          bytes,
          filename: '${fieldName}_upload.${ext.isNotEmpty ? ext : 'bin'}',
        );
      } catch (e) {
        debugPrint('CommonFormApi buildMultipartFile (data URI) error: $e');
        return null;
      }
    }

    if (kIsWeb) {
      try {
        final xFile = XFile(path);
        final bytes = await xFile.readAsBytes();
        if (bytes.isEmpty) return null;
        final fileName = extractFileName(
          xFile.name.isNotEmpty ? xFile.name : path,
          fallback: 'upload.jpg',
        );
        return http.MultipartFile.fromBytes(
          fieldName,
          bytes,
          filename: fileName.contains('.') ? fileName : '$fileName.jpg',
        );
      } catch (e) {
        debugPrint('CommonFormApi buildMultipartFile (web) error: $e');
        return null;
      }
    }

    final file = File(path);
    if (await file.exists()) {
      return http.MultipartFile.fromPath(fieldName, file.path);
    }
    return null;
  }

  static Future<Map<String, dynamic>> _submitWrite({
    required String type,
    String? form,
    required Map<String, String> fields,
    required Map<String, String?> files,
    Map<String, List<String>> multiFiles = const {},
  }) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final lt = await AppSessionService.getLt();
      final ln = await AppSessionService.getLn();
      final deviceId = await AppSessionService.getDeviceId();

      final requestFields = <String, String>{
        'type': type,
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        if (form != null && form.isNotEmpty) 'form': form,
        ...fields,
      };

      final multipartFiles = <http.MultipartFile>[];
      for (final entry in multiFiles.entries) {
        final validPaths = entry.value
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .toList();
        if (validPaths.isEmpty) continue;
        final multipartKey =
            validPaths.length > 1 ? '${entry.key}[]' : entry.key;
        for (final path in validPaths) {
          final multipart = await buildMultipartFile(multipartKey, path);
          if (multipart != null) {
            multipartFiles.add(multipart);
          }
        }
      }
      for (final entry in files.entries) {
        if (multiFiles.containsKey(entry.key) &&
            (multiFiles[entry.key]?.isNotEmpty ?? false)) {
          continue;
        }
        final multipart = await buildMultipartFile(entry.key, entry.value);
        if (multipart != null) {
          multipartFiles.add(multipart);
        }
      }

      debugPrint(
        'CommonFormApi ($type) Fields: $requestFields | Files: ${multipartFiles.map((e) => '${e.field}:${e.filename ?? ''}(${e.length}B)').toList()}',
      );

      final http.Response response;
      if (multipartFiles.isNotEmpty) {
        final multipartRequest = http.MultipartRequest(
          'POST',
          Uri.parse(apiUrl),
        );
        multipartRequest.fields.addAll(requestFields);
        multipartRequest.files.addAll(multipartFiles);
        final streamed =
            await multipartRequest.send().timeout(const Duration(seconds: 30));
        response = await http.Response.fromStream(streamed);
      } else {
        response = await http
            .post(Uri.parse(apiUrl), body: requestFields)
            .timeout(const Duration(seconds: 20));
      }

      debugPrint('CommonFormApi ($type) Status: ${response.statusCode}');
      debugPrint('CommonFormApi ($type) Response: ${response.body}');

      return _parseJsonResponse(response);
    } on FormatException catch (e) {
      debugPrint('CommonFormApi ($type) Invalid JSON: $e');
      return {
        'error': true,
        'message': 'Server error occurred. Please try again later.',
      };
    } catch (e) {
      debugPrint('CommonFormApi ($type) Exception: $e');
      return {
        'error': true,
        'message': 'Unable to save data. Please check your internet connection.',
      };
    }
  }

  static Map<String, dynamic> _parseJsonResponse(http.Response response) {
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
  }
}
