import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'app_session_service.dart';

class AreaStateItem {
  final int id;
  final String name;

  const AreaStateItem({required this.id, required this.name});

  factory AreaStateItem.fromJson(Map<String, dynamic> json) {
    return AreaStateItem(
      id: int.tryParse('${json['state_id'] ?? json['id'] ?? 0}') ?? 0,
      name: '${json['state_name'] ?? json['name'] ?? ''}'.trim(),
    );
  }
}

class AreaDistrictItem {
  final int id;
  final String name;

  const AreaDistrictItem({required this.id, required this.name});

  factory AreaDistrictItem.fromJson(Map<String, dynamic> json) {
    return AreaDistrictItem(
      id: int.tryParse('${json['district_id'] ?? json['id'] ?? 0}') ?? 0,
      name: '${json['district_name'] ?? json['name'] ?? ''}'.trim(),
    );
  }
}

class AreaLocationItem {
  final int id;
  final String name;
  final String pincode;

  const AreaLocationItem({
    required this.id,
    required this.name,
    required this.pincode,
  });

  factory AreaLocationItem.fromJson(Map<String, dynamic> json) {
    final rawPin = '${json['pincode'] ?? ''}'.trim();
    return AreaLocationItem(
      id: int.tryParse('${json['id'] ?? json['area_id'] ?? 0}') ?? 0,
      name: '${json['area_name'] ?? json['name'] ?? ''}'.trim(),
      pincode: rawPin.toLowerCase() == 'null' ? '' : rawPin,
    );
  }
}

class AreaDropdownResult<T> {
  final List<T> items;
  final String? errorMessage;

  const AreaDropdownResult({required this.items, this.errorMessage});

  bool get hasError => errorMessage != null;
}

class AreaDropdownApi {
  AreaDropdownApi._();

  static List<AreaStateItem>? _statesCache;
  static final Map<int, List<AreaDistrictItem>> _districtsCache = {};
  static final Map<String, List<AreaLocationItem>> _areasCache = {};

  /// Fetch all states (`type: 1029`, `level: state`).
  static Future<AreaDropdownResult<AreaStateItem>> fetchStates({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _statesCache != null && _statesCache!.isNotEmpty) {
      return AreaDropdownResult(items: _statesCache!);
    }

    final decoded = await _postAreaRequest(const {'level': 'state'});
    final hasError = decoded['error'] == true || decoded['error'] == 'true';
    if (hasError) {
      return AreaDropdownResult(
        items: const [],
        errorMessage: (decoded['message'] ??
                decoded['error_msg'] ??
                'Unable to load states.')
            .toString(),
      );
    }

    final items = _parseList(decoded['data'], AreaStateItem.fromJson)
        .where((e) => e.id > 0 && e.name.isNotEmpty)
        .toList();
    if (items.isNotEmpty) {
      _statesCache = items;
    }
    return AreaDropdownResult(items: items);
  }

  /// Fetch districts for [stateId] (`type: 1029`, `level: district`).
  static Future<AreaDropdownResult<AreaDistrictItem>> fetchDistricts({
    required int stateId,
    bool forceRefresh = false,
  }) async {
    if (stateId <= 0) {
      return const AreaDropdownResult(items: []);
    }

    final cached = _districtsCache[stateId];
    if (!forceRefresh && cached != null && cached.isNotEmpty) {
      return AreaDropdownResult(items: cached);
    }

    final decoded = await _postAreaRequest({
      'level': 'district',
      'state_id': '$stateId',
    });
    final hasError = decoded['error'] == true || decoded['error'] == 'true';
    if (hasError) {
      return AreaDropdownResult(
        items: const [],
        errorMessage: (decoded['message'] ??
                decoded['error_msg'] ??
                'Unable to load districts.')
            .toString(),
      );
    }

    final items = _parseList(decoded['data'], AreaDistrictItem.fromJson)
        .where((e) => e.id > 0 && e.name.isNotEmpty)
        .toList();
    if (items.isNotEmpty) {
      _districtsCache[stateId] = items;
    }
    return AreaDropdownResult(items: items);
  }

  /// Fetch areas (with pincodes) for [stateId] and [districtId] (`type: 1029`, `level: area`).
  static Future<AreaDropdownResult<AreaLocationItem>> fetchAreas({
    required int stateId,
    required int districtId,
    bool forceRefresh = false,
  }) async {
    if (stateId <= 0 || districtId <= 0) {
      return const AreaDropdownResult(items: []);
    }

    final cacheKey = '${stateId}_$districtId';
    final cached = _areasCache[cacheKey];
    if (!forceRefresh && cached != null && cached.isNotEmpty) {
      return AreaDropdownResult(items: cached);
    }

    final decoded = await _postAreaRequest({
      'level': 'area',
      'state_id': '$stateId',
      'district_id': '$districtId',
    });
    final hasError = decoded['error'] == true || decoded['error'] == 'true';
    if (hasError) {
      return AreaDropdownResult(
        items: const [],
        errorMessage: (decoded['message'] ??
                decoded['error_msg'] ??
                'Unable to load areas.')
            .toString(),
      );
    }

    final items = _parseList(decoded['data'], AreaLocationItem.fromJson)
        .where((e) => e.id > 0 && e.name.isNotEmpty)
        .toList();
    if (items.isNotEmpty) {
      _areasCache[cacheKey] = items;
    }
    return AreaDropdownResult(items: items);
  }

  /// Resolves a human-readable location label from stored IDs or names.
  static Future<String> resolveDisplayLocation({
    String? state,
    String? district,
    String? area,
  }) async {
    final cleanArea = (area ?? '').trim();
    final cleanDistrict = (district ?? '').trim();
    final cleanState = (state ?? '').trim();

    final areaId = int.tryParse(cleanArea);
    final districtId = int.tryParse(cleanDistrict);
    final stateId = int.tryParse(cleanState);

    if (cleanArea.isNotEmpty && areaId == null) {
      return cleanArea;
    }

    if (stateId != null && stateId > 0) {
      if (districtId != null && districtId > 0 && areaId != null && areaId > 0) {
        final areas = await fetchAreas(stateId: stateId, districtId: districtId);
        for (final item in areas.items) {
          if (item.id == areaId) return item.name;
        }
      }
      if (districtId != null && districtId > 0) {
        final districts = await fetchDistricts(stateId: stateId);
        for (final item in districts.items) {
          if (item.id == districtId) return item.name;
        }
      }
      final states = await fetchStates();
      for (final item in states.items) {
        if (item.id == stateId) return item.name;
      }
    }

    if (cleanDistrict.isNotEmpty && districtId == null) return cleanDistrict;
    if (cleanState.isNotEmpty && stateId == null) return cleanState;
    return 'India';
  }

  static List<T> _parseList<T>(
    dynamic rawData,
    T Function(Map<String, dynamic>) mapper,
  ) {
    if (rawData is! List) return const [];
    final results = <T>[];
    for (final entry in rawData) {
      if (entry is Map<String, dynamic>) {
        results.add(mapper(entry));
      } else if (entry is Map) {
        results.add(mapper(Map<String, dynamic>.from(entry)));
      }
    }
    return results;
  }

  static Future<Map<String, dynamic>> _postAreaRequest(
    Map<String, String> extraBody,
  ) async {
    try {
      final apiUrl = await AppSessionService.getApiUrl();
      final cid = await AppSessionService.getCid();
      final location = await AppSessionService.getLocationOrDefault();
      final lt = location['lt'] ?? AppSessionService.defaultLt;
      final ln = location['ln'] ?? AppSessionService.defaultLn;
      final deviceId = await AppSessionService.getDeviceId();

      final requestBody = <String, String>{
        'type': '1029',
        'cid': cid,
        'lt': lt,
        'ln': ln,
        'device_id': deviceId,
        ...extraBody,
      };

      debugPrint('AreaDropdownApi (1029) Request: $requestBody');
      final response = await http
          .post(Uri.parse(apiUrl), body: requestBody)
          .timeout(const Duration(seconds: 20));
      debugPrint('AreaDropdownApi (1029) Status: ${response.statusCode}');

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
      debugPrint('AreaDropdownApi (1029) Invalid JSON: $e');
      return {
        'error': true,
        'message': 'Server error occurred. Please try again later.',
      };
    } catch (e) {
      debugPrint('AreaDropdownApi (1029) Exception: $e');
      return {
        'error': true,
        'message': 'Unable to load location data. Please check your connection.',
      };
    }
  }
}
