import 'package:flutter/services.dart';
import '../../services/common_form_api.dart';

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class CompanyKycValidators {
  CompanyKycValidators._();

  static final RegExp panPattern = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final RegExp aadharPattern = RegExp(r'^\d{12}$');

  static String? validateRegNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter registration number';
    }
    if (trimmed.length > 20) {
      return 'Registration number must be at most 20 digits';
    }
    return null;
  }

  static String? validatePanNumber(String? value) {
    final trimmed = (value ?? '').trim().toUpperCase();
    if (trimmed.isEmpty) {
      return 'Please enter PAN number';
    }
    if (!panPattern.hasMatch(trimmed)) {
      return 'Enter valid PAN number (e.g. ABCDE1234F)';
    }
    return null;
  }

  static String? validateAadharNumber(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter Aadhaar number';
    }
    if (!aadharPattern.hasMatch(trimmed)) {
      return 'Enter valid 12-digit Aadhaar number';
    }
    return null;
  }
}

class CompanyRegistrationData {
  String? recordId;

  // Step 1: Company Details (`name`, `owner_name`, `logo`)
  String companyName;
  String? logoPath;
  String? logoUrl;
  String? logoName;

  // Step 2: Contact & Address (`mobile_no`, `email`, `address`, `state`, `district`, `city`, `pincode`)
  String mobileNumber;
  String email;
  String fullAddress;
  String? state;
  String? district;
  String city;
  String pinCode;

  // Step 3: Registration & KYC Documents
  // Order: reg_no, regis_certificate, pan_no, pan_card, aadhar_no, aadhar_proof, address_proof
  String authorizedPerson;
  String registrationNumber;
  List<String> certPaths;
  List<String> certUrls;
  List<String> certNames;
  String panNumber;
  List<String> panPaths;
  List<String> panUrls;
  List<String> panNames;
  String aadharNumber;
  List<String> aadharProofPaths;
  List<String> aadharProofUrls;
  List<String> aadharProofNames;
  List<String> addressProofPaths;
  List<String> addressProofUrls;
  List<String> addressProofNames;

  CompanyRegistrationData({
    this.recordId,
    this.companyName = '',
    this.registrationNumber = '',
    this.logoPath,
    this.logoUrl,
    this.logoName,
    this.mobileNumber = '',
    this.email = '',
    this.fullAddress = '',
    this.state,
    this.district,
    this.city = '',
    this.pinCode = '',
    this.authorizedPerson = '',
    List<String>? certPaths,
    List<String>? certUrls,
    List<String>? certNames,
    this.panNumber = '',
    List<String>? panPaths,
    List<String>? panUrls,
    List<String>? panNames,
    this.aadharNumber = '',
    List<String>? aadharProofPaths,
    List<String>? aadharProofUrls,
    List<String>? aadharProofNames,
    List<String>? addressProofPaths,
    List<String>? addressProofUrls,
    List<String>? addressProofNames,
    String? certPath,
    String? certUrl,
    String? certName,
    String? panPath,
    String? panUrl,
    String? panName,
    String? aadharProofPath,
    String? aadharProofUrl,
    String? aadharProofName,
    String? addressProofPath,
    String? addressProofUrl,
    String? addressProofName,
  })  : certPaths = certPaths ?? _singleOrEmpty(certPath),
        certUrls = certUrls ?? _singleOrEmpty(certUrl),
        certNames = certNames ?? _singleOrEmpty(certName),
        panPaths = panPaths ?? _singleOrEmpty(panPath),
        panUrls = panUrls ?? _singleOrEmpty(panUrl),
        panNames = panNames ?? _singleOrEmpty(panName),
        aadharProofPaths =
            aadharProofPaths ?? _singleOrEmpty(aadharProofPath),
        aadharProofUrls = aadharProofUrls ?? _singleOrEmpty(aadharProofUrl),
        aadharProofNames = aadharProofNames ?? _singleOrEmpty(aadharProofName),
        addressProofPaths =
            addressProofPaths ?? _singleOrEmpty(addressProofPath),
        addressProofUrls = addressProofUrls ?? _singleOrEmpty(addressProofUrl),
        addressProofNames =
            addressProofNames ?? _singleOrEmpty(addressProofName);

  static List<String> _singleOrEmpty(String? val) {
    final clean = val?.trim() ?? '';
    return clean.isEmpty ? <String>[] : <String>[clean];
  }

  String? get certPath => certPaths.isNotEmpty ? certPaths.first : null;
  String? get certUrl => certUrls.isNotEmpty ? certUrls.first : null;
  String? get certName => certNames.isNotEmpty ? certNames.first : null;

  String? get panPath => panPaths.isNotEmpty ? panPaths.first : null;
  String? get panUrl => panUrls.isNotEmpty ? panUrls.first : null;
  String? get panName => panNames.isNotEmpty ? panNames.first : null;

  String? get aadharProofPath =>
      aadharProofPaths.isNotEmpty ? aadharProofPaths.first : null;
  String? get aadharProofUrl =>
      aadharProofUrls.isNotEmpty ? aadharProofUrls.first : null;
  String? get aadharProofName =>
      aadharProofNames.isNotEmpty ? aadharProofNames.first : null;

  String? get addressProofPath =>
      addressProofPaths.isNotEmpty ? addressProofPaths.first : null;
  String? get addressProofUrl =>
      addressProofUrls.isNotEmpty ? addressProofUrls.first : null;
  String? get addressProofName =>
      addressProofNames.isNotEmpty ? addressProofNames.first : null;

  bool get hasLogo =>
      (logoPath != null && logoPath!.trim().isNotEmpty) ||
      (logoUrl != null && logoUrl!.trim().isNotEmpty);

  bool get hasCert => certPaths.isNotEmpty || certUrls.isNotEmpty;

  bool get hasPan => panPaths.isNotEmpty || panUrls.isNotEmpty;

  bool get hasAadharProof =>
      aadharProofPaths.isNotEmpty || aadharProofUrls.isNotEmpty;

  bool get hasAddressProof =>
      addressProofPaths.isNotEmpty || addressProofUrls.isNotEmpty;

  double get completionProgress {
    final checks = <bool>[
      companyName.trim().isNotEmpty,
      registrationNumber.trim().isNotEmpty,
      hasLogo,
      mobileNumber.trim().isNotEmpty,
      email.trim().isNotEmpty,
      fullAddress.trim().isNotEmpty,
      (state ?? '').trim().isNotEmpty,
      (district ?? '').trim().isNotEmpty,
      city.trim().isNotEmpty,
      pinCode.trim().isNotEmpty,
      authorizedPerson.trim().isNotEmpty,
      hasCert,
      panNumber.trim().isNotEmpty,
      hasPan,
      aadharNumber.trim().isNotEmpty,
      hasAadharProof,
      hasAddressProof,
    ];
    final filled = checks.where((c) => c).length;
    return filled / checks.length;
  }

  int get completionPercent => (completionProgress * 100).round();

  factory CompanyRegistrationData.fromApiMap(Map<String, dynamic> map) {
    String cleanStr(dynamic val) {
      if (val == null) return '';
      final s = '$val'.trim();
      return s.toLowerCase() == 'null' ? '' : s;
    }

    String? cleanOptStr(dynamic val) {
      final s = cleanStr(val);
      return s.isEmpty ? null : s;
    }

    String? cleanIdOrStr(dynamic primary, dynamic fallbackId) {
      final first = cleanOptStr(primary);
      if (first != null && first != '0') return first;
      final fallback = cleanOptStr(fallbackId);
      if (fallback != null && fallback != '0') return fallback;
      return null;
    }

    List<String> extractNames(List<String> urls, String fallback) {
      return urls
          .map((url) => CommonFormApi.extractFileName(url, fallback: fallback))
          .toList();
    }

    final rawLogo = cleanOptStr(map['logo']);
    final certUrls = CommonFormApi.parseMediaUrls(map['regis_certificate']);
    final panUrls = CommonFormApi.parseMediaUrls(map['pan_card']);
    final aadharProofUrls = CommonFormApi.parseMediaUrls(map['aadhar_proof']);
    final addressProofUrls =
        CommonFormApi.parseMediaUrls(map['address_proof']);

    return CompanyRegistrationData(
      recordId: cleanOptStr(map['id']),
      companyName: cleanStr(map['name']),
      registrationNumber: cleanStr(map['reg_no']),
      logoUrl: CommonFormApi.resolveMediaUrl(rawLogo),
      logoName: rawLogo != null
          ? CommonFormApi.extractFileName(rawLogo, fallback: 'logo.png')
          : null,
      mobileNumber: cleanStr(map['mobile_no']),
      email: cleanStr(map['email']),
      fullAddress: cleanStr(map['address']),
      state: cleanIdOrStr(map['state'], map['state_id']),
      district: cleanIdOrStr(map['district'], map['district_id']),
      city: cleanIdOrStr(map['city'], map['area_id']) ?? '',
      pinCode: cleanStr(map['pincode']),
      authorizedPerson: cleanStr(map['owner_name']),
      certUrls: certUrls,
      certNames: extractNames(certUrls, 'certificate.pdf'),
      panNumber: cleanStr(map['pan_no']).toUpperCase(),
      panUrls: panUrls,
      panNames: extractNames(panUrls, 'pan_card.jpg'),
      aadharNumber: cleanStr(map['aadhar_no']),
      aadharProofUrls: aadharProofUrls,
      aadharProofNames: extractNames(aadharProofUrls, 'aadhar_proof.jpg'),
      addressProofUrls: addressProofUrls,
      addressProofNames: extractNames(addressProofUrls, 'address_proof.pdf'),
    );
  }

  Map<String, String> toApiFields() {
    return <String, String>{
      'mobile_no': mobileNumber.trim(),
      'name': companyName.trim(),
      'reg_no': registrationNumber.trim(),
      'pan_no': panNumber.trim().toUpperCase(),
      'aadhar_no': aadharNumber.trim(),
      'email': email.trim(),
      'address': fullAddress.trim(),
      'district': (district ?? '').trim(),
      'city': city.trim(),
      'state': (state ?? '').trim(),
      'pincode': pinCode.trim(),
      'owner_name': authorizedPerson.trim(),
    };
  }

  Map<String, String?> toApiFiles() {
    return <String, String?>{
      'logo': logoPath,
      'regis_certificate': certPath,
      'pan_card': panPath,
      'aadhar_proof': aadharProofPath,
      'address_proof': addressProofPath,
    };
  }

  Map<String, List<String>> toApiMultiFiles() {
    return <String, List<String>>{
      if (logoPath != null && logoPath!.trim().isNotEmpty)
        'logo': [logoPath!.trim()],
      if (certPaths.isNotEmpty)
        'regis_certificate': List<String>.from(certPaths),
      if (panPaths.isNotEmpty) 'pan_card': List<String>.from(panPaths),
      if (aadharProofPaths.isNotEmpty)
        'aadhar_proof': List<String>.from(aadharProofPaths),
      if (addressProofPaths.isNotEmpty)
        'address_proof': List<String>.from(addressProofPaths),
    };
  }
}
