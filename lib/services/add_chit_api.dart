import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../company_registration/enquiry/enquiry_model.dart';
import '../company_registration/my_listing/chit_group_model.dart';
import 'app_session_service.dart';
import 'common_form_api.dart';

class AddChitApi {
  AddChitApi._();

  static String _cleanNumeric(String value) {
    return value.replaceAll(',', '').trim();
  }

  static Future<({String apiUrl, Map<String, String> params})>
      _buildBaseParams(String type, {bool includeLedId = true}) async {
    final apiUrl = await AppSessionService.getApiUrl();
    final cid = await AppSessionService.getCid();
    final lt = await AppSessionService.getLt();
    final ln = await AppSessionService.getLn();
    final deviceId = await AppSessionService.getDeviceId();

    final params = <String, String>{
      'type': type,
      'cid': cid,
      'lt': lt,
      'ln': ln,
      'device_id': deviceId,
    };

    if (includeLedId) {
      var userId = await AppSessionService.getUserId();
      if (userId == null || userId <= 0) {
        final existing = await CommonFormApi.selectCurrentUser();
        final record = existing['record'];
        if (record is Map<String, dynamic> && record['id'] != null) {
          userId = int.tryParse('${record['id']}');
        }
      }
      params['led_id'] = '${userId ?? ''}';
    }

    return (apiUrl: apiUrl, params: params);
  }

  static Future<Map<String, dynamic>> _post(
    String type,
    Map<String, String> extraBody, {
    required String networkErrorMessage,
    bool includeLedId = true,
    Map<String, String?>? filePaths,
  }) async {
    try {
      final base = await _buildBaseParams(type, includeLedId: includeLedId);
      final requestBody = <String, String>{
        ...base.params,
        ...extraBody,
      };

      final multipartFiles = <http.MultipartFile>[];
      if (filePaths != null) {
        for (final entry in filePaths.entries) {
          final multipart =
              await CommonFormApi.buildMultipartFile(entry.key, entry.value);
          if (multipart != null) {
            multipartFiles.add(multipart);
          }
        }
      }

      debugPrint(
        'AddChitApi ($type) Request: $requestBody | Files: ${multipartFiles.map((e) => e.field).toList()}',
      );

      final http.Response response;
      if (multipartFiles.isNotEmpty) {
        final multipartRequest = http.MultipartRequest(
          'POST',
          Uri.parse(base.apiUrl),
        );
        multipartRequest.fields.addAll(requestBody);
        multipartRequest.files.addAll(multipartFiles);
        final streamed =
            await multipartRequest.send().timeout(const Duration(seconds: 30));
        response = await http.Response.fromStream(streamed);
      } else {
        response = await http
            .post(Uri.parse(base.apiUrl), body: requestBody)
            .timeout(const Duration(seconds: 20));
      }

      debugPrint('AddChitApi ($type) Status: ${response.statusCode}');
      debugPrint('AddChitApi ($type) Response: ${response.body}');

      if (response.statusCode != 200) {
        return {
          'error': true,
          'error_msg': 'Server error (${response.statusCode}). Please try again.',
        };
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return {
          'error': true,
          'error_msg': 'Invalid response format from server.',
        };
      }

      return decoded;
    } on FormatException catch (e) {
      debugPrint('AddChitApi ($type) Invalid JSON: $e');
      return {
        'error': true,
        'error_msg': 'Server error occurred. Please try again later.',
      };
    } catch (e) {
      debugPrint('AddChitApi ($type) Exception: $e');
      return {
        'error': true,
        'error_msg': networkErrorMessage,
      };
    }
  }

  /// Creates a new chit scheme (`type: 1015`).
  static Future<Map<String, dynamic>> createChit(ChitGroupModel model) async {
    return _post(
      '1015',
      {
        'scheme_name': model.schemeName.trim(),
        'chit_type': model.chitType.trim(),
        'group_name': model.groupId.trim(),
        'branch': model.branch.trim(),
        'chit_value': _cleanNumeric(model.targetAmount),
        'due_amount': _cleanNumeric(model.monthlySubscription),
        'max_bid': _cleanNumeric(model.maximumBid),
        'total_sub': _cleanNumeric(model.totalMembers),
        'vacancy': _cleanNumeric(model.availableVacancies),
        'duration': model.durationDigits,
        'instl_type': model.frequency.trim(),
        'start_date': model.startDate.trim(),
        'descr': model.description.trim(),
        'terms_and_cond': model.termsAndConditions.trim(),
        'contct_info': model.contactInfo.trim(),
        'pso_date': model.psoDate.trim(),
        'pso_no': model.psoNo.trim(),
        'agr_date': model.agrDate.trim(),
        'agr_num': model.agrNum.trim(),
        'fd_date': model.fdDate.trim(),
        'fd_no': model.fdNo.trim(),
        'fd_maturity': model.fdMaturity.trim(),
        'fd_amount': _cleanNumeric(model.fdAmount),
      },
      filePaths: {
        'tarif_imge': model.tariffChartPath,
      },
      networkErrorMessage:
          'Unable to publish chit scheme. Please check your internet connection.',
    );
  }

  /// Submits a chit enquiry (`type: 1018`).
  static Future<Map<String, dynamic>> sendEnquiry({
    required String chitId,
    required String name,
    required String mobile,
    required String location,
  }) async {
    final appVersion = await AppSessionService.getAppVersion();
    return _post(
      '1018',
      {
        'version': appVersion,
        'chit_id': chitId.trim(),
        'name': name.trim(),
        'mobile': mobile.trim(),
        'location': location.trim(),
      },
      includeLedId: true,
      networkErrorMessage:
          'Unable to submit enquiry. Please check your internet connection.',
    );
  }

  /// Fetches company's listed chit schemes (`type: 1017`).
  static Future<
      ({
        bool success,
        String message,
        int total,
        List<ChitGroupModel> schemes,
      })> fetchMyListings() => _fetchSchemesList('1017', includeLedId: true);

  /// Fetches all public chit plans for Join Chit (`type: 1016`).
  static Future<
      ({
        bool success,
        String message,
        int total,
        List<ChitGroupModel> schemes,
      })> fetchChitPlans() => _fetchSchemesList('1016', includeLedId: false);

  static Future<
      ({
        bool success,
        String message,
        int total,
        List<ChitGroupModel> schemes,
      })> _fetchSchemesList(
    String type, {
    required bool includeLedId,
  }) async {
    final res = await _post(
      type,
      const {},
      includeLedId: includeLedId,
      networkErrorMessage:
          'Unable to load chit schemes. Please check your internet connection.',
    );

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        (res['error'] == false && res['data'] is List);

    if (!isSuccess) {
      final msg =
          (res['error_msg'] ?? res['message'] ?? 'Failed to fetch schemes')
              .toString();
      return (
        success: false,
        message: msg,
        total: 0,
        schemes: <ChitGroupModel>[],
      );
    }

    final rawData = res['data'];
    final schemes = <ChitGroupModel>[];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          schemes.add(ChitGroupModel.fromJson(item));
        } else if (item is Map) {
          schemes.add(ChitGroupModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final total = int.tryParse('${res['total'] ?? ''}') ?? schemes.length;
    final msg = (res['message'] ?? 'Schemes fetched successfully').toString();

    return (
      success: true,
      message: msg,
      total: total,
      schemes: schemes,
    );
  }

  /// Fetches the current user's submitted enquiries (`type: 1020`).
  static Future<
      ({
        bool success,
        String message,
        int total,
        List<UserEnquiryItem> enquiries,
      })> fetchMyEnquiries() async {
    final res = await _post(
      '1020',
      const {},
      includeLedId: true,
      networkErrorMessage:
          'Unable to load your enquiries. Please check your internet connection.',
    );

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        (res['error'] == false && res['data'] is List);

    if (!isSuccess) {
      final msg = (res['error_msg'] ??
              res['message'] ??
              'Failed to fetch enquiries')
          .toString();
      return (
        success: false,
        message: msg,
        total: 0,
        enquiries: <UserEnquiryItem>[],
      );
    }

    final rawData = res['data'];
    final enquiries = <UserEnquiryItem>[];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          enquiries.add(UserEnquiryItem.fromJson(item));
        } else if (item is Map) {
          enquiries.add(
              UserEnquiryItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final total = int.tryParse('${res['total'] ?? ''}') ?? enquiries.length;
    final msg = (res['message'] ?? 'Enquiries fetched successfully').toString();

    return (
      success: true,
      message: msg,
      total: total,
      enquiries: enquiries,
    );
  }

  /// Fetches company leads received (`type: 1019`).
  static Future<
      ({
        bool success,
        String message,
        int total,
        List<EnquiryModel> leads,
      })> fetchMyLeads() async {
    final res = await _post(
      '1019',
      const {},
      includeLedId: true,
      networkErrorMessage:
          'Unable to load leads. Please check your internet connection.',
    );

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        (res['error'] == false && res['data'] is List);

    if (!isSuccess) {
      final msg = (res['error_msg'] ?? res['message'] ?? 'Failed to fetch leads')
          .toString();
      return (
        success: false,
        message: msg,
        total: 0,
        leads: <EnquiryModel>[],
      );
    }

    final rawData = res['data'];
    final leads = <EnquiryModel>[];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          leads.add(EnquiryModel.fromLeadJson(item));
        } else if (item is Map) {
          leads.add(EnquiryModel.fromLeadJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final total = int.tryParse('${res['total'] ?? ''}') ?? leads.length;
    final msg = (res['message'] ?? 'Leads fetched successfully').toString();

    return (
      success: true,
      message: msg,
      total: total,
      leads: leads,
    );
  }

  /// Toggles/inserts a chit scheme in the user's wishlist (`type: 1021`).
  static Future<({bool success, bool? isWishlisted, String message})>
      toggleWishlist(String chitId) async {
    final res = await _post(
      '1021',
      {'chit_id': chitId.trim()},
      includeLedId: true,
      networkErrorMessage:
          'Unable to update wishlist. Please check your internet connection.',
    );

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        res['error'] == false;
    final msg = (res['error_msg'] ??
            res['message'] ??
            (isSuccess ? 'Updated wishlist' : 'Failed to update wishlist'))
        .toString();

    bool? wishlisted;
    if (res.containsKey('wishlist') && res['wishlist'] != null) {
      final raw = res['wishlist'];
      wishlisted = raw == true || raw == 'true' || raw == 1 || raw == '1';
    }

    return (success: isSuccess, isWishlisted: wishlisted, message: msg);
  }

  /// Fetches the user's saved wishlist chits (`type: 1022`).
  static Future<
      ({
        bool success,
        String message,
        int total,
        List<Map<String, dynamic>> items,
      })> fetchWishlist() async {
    final res = await _post(
      '1022',
      const {},
      includeLedId: true,
      networkErrorMessage:
          'Unable to load saved chits. Please check your internet connection.',
    );

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        (res['error'] == false && res['data'] is List);

    if (!isSuccess) {
      final msg =
          (res['error_msg'] ?? res['message'] ?? 'Failed to fetch wishlist')
              .toString();
      return (
        success: false,
        message: msg,
        total: 0,
        items: <Map<String, dynamic>>[],
      );
    }

    final rawData = res['data'];
    final items = <Map<String, dynamic>>[];
    if (rawData is List) {
      for (final entry in rawData) {
        if (entry is! Map) continue;
        final row = Map<String, dynamic>.from(entry);
        final rawChit = row['chit'];
        if (rawChit is Map) {
          final chitMap = Map<String, dynamic>.from(rawChit);
          if ((chitMap['id'] == null || '${chitMap['id']}'.trim().isEmpty) &&
              row['chit_id'] != null) {
            chitMap['id'] = row['chit_id'];
          }
          final model = ChitGroupModel.fromJson(chitMap);
          final planMap = model.toChitPlanMap();
          planMap['wishlistId'] = '${row['wishlist_id'] ?? ''}'.trim();
          planMap['isSaved'] = true;
          items.add(planMap);
        }
      }
    }

    final total = int.tryParse('${res['total'] ?? ''}') ?? items.length;
    final msg = (res['message'] ?? 'Wishlist fetched successfully').toString();

    final needsEnrichment = items.any(
      (item) => '${item['tickets'] ?? ''}'.trim().isEmpty,
    );
    if (needsEnrichment && items.isNotEmpty) {
      final plansRes = await fetchChitPlans();
      if (plansRes.success && plansRes.schemes.isNotEmpty) {
        final byId = <String, Map<String, dynamic>>{
          for (final scheme in plansRes.schemes)
            if (scheme.id.trim().isNotEmpty) scheme.id.trim(): scheme.toChitPlanMap(),
        };
        for (var i = 0; i < items.length; i++) {
          final current = items[i];
          final full = byId['${current['id'] ?? ''}'.trim()];
          if (full == null) continue;
          final merged = Map<String, dynamic>.from(full);
          for (final entry in current.entries) {
            final v = entry.value;
            if (v != null && '$v'.trim().isNotEmpty && '$v'.trim() != '-') {
              merged[entry.key] = v;
            }
          }
          merged['wishlistId'] = current['wishlistId'] ?? '';
          merged['isSaved'] = true;
          items[i] = merged;
        }
      }
    }

    return (success: true, message: msg, total: total, items: items);
  }
}

class UserEnquiryItem {
  final String id;
  final String chitId;
  final String name;
  final String mobile;
  final String location;
  final String addedOn;
  final ChitGroupModel? chit;

  const UserEnquiryItem({
    required this.id,
    required this.chitId,
    required this.name,
    required this.mobile,
    required this.location,
    required this.addedOn,
    this.chit,
  });

  factory UserEnquiryItem.fromJson(Map<String, dynamic> json) {
    final rawChit = json['chit'];
    final chitModel = rawChit is Map
        ? ChitGroupModel.fromJson(Map<String, dynamic>.from(rawChit))
        : null;

    return UserEnquiryItem(
      id: '${json['id'] ?? ''}'.trim(),
      chitId: '${json['chit_id'] ?? ''}'.trim(),
      name: '${json['name'] ?? ''}'.trim(),
      mobile: '${json['mobile'] ?? ''}'.trim(),
      location: '${json['location'] ?? ''}'.trim(),
      addedOn: '${json['added_on'] ?? ''}'.trim(),
      chit: chitModel,
    );
  }
}
