class ChitGroupModel {
  String id;
  String ledId;
  String status;
  String schemeName;
  String chitType;
  String groupId;
  String branch;
  String targetAmount;
  String monthlySubscription;
  String maximumBid;
  String dividendInfo;
  String totalMembers;
  String availableVacancies;
  String duration;
  String frequency;
  String startDate;
  String description;
  String termsAndConditions;
  String contactInfo;
  String? tariffChartPath;
  String? tariffChartName;
  String tariffImageUrl;

  // Step 3: PSO, Agreement & FD details
  String psoDate;
  String psoNo;
  String agrDate;
  String agrNum;
  String fdDate;
  String fdNo;
  String fdMaturity;
  String fdAmount;
  String addedOn;

  // Owner details (from type 1016)
  String ownerName;
  String ownerLogo;
  String ownerCity;
  String ownerDistrict;
  String ownerMobile;

  bool isActive;

  ChitGroupModel({
    this.id = '',
    this.ledId = '',
    this.status = '',
    this.schemeName = '',
    this.chitType = 'Monthly',
    this.groupId = '',
    this.branch = '',
    this.targetAmount = '',
    this.monthlySubscription = '',
    this.maximumBid = '',
    this.dividendInfo = '',
    this.totalMembers = '',
    this.availableVacancies = '',
    this.duration = '',
    this.frequency = 'Monthly',
    this.startDate = '',
    this.description = '',
    this.termsAndConditions = '',
    this.contactInfo = '',
    this.tariffChartPath,
    this.tariffChartName,
    this.tariffImageUrl = '',
    this.psoDate = '',
    this.psoNo = '',
    this.agrDate = '',
    this.agrNum = '',
    this.fdDate = '',
    this.fdNo = '',
    this.fdMaturity = '',
    this.fdAmount = '',
    this.addedOn = '',
    this.ownerName = '',
    this.ownerLogo = '',
    this.ownerCity = '',
    this.ownerDistrict = '',
    this.ownerMobile = '',
    this.isActive = true,
  });

  factory ChitGroupModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = '${json['status'] ?? ''}'.trim();
    final normalizedStatus = rawStatus.toLowerCase();
    final isInactive = normalizedStatus == 'inactive' ||
        normalizedStatus == '0' ||
        normalizedStatus == 'false' ||
        normalizedStatus == 'disabled' ||
        normalizedStatus == 'closed';

    final rawOwner = json['owner'];
    final owner = rawOwner is Map
        ? Map<String, dynamic>.from(rawOwner)
        : const <String, dynamic>{};

    return ChitGroupModel(
      id: '${json['id'] ?? ''}'.trim(),
      ledId: '${json['led_id'] ?? ''}'.trim(),
      status: rawStatus,
      schemeName: '${json['scheme_name'] ?? ''}'.trim(),
      chitType: '${json['chit_type'] ?? 'Monthly'}'.trim(),
      groupId: '${json['group_name'] ?? ''}'.trim(),
      branch: '${json['branch'] ?? ''}'.trim(),
      targetAmount: '${json['chit_value'] ?? ''}'.trim(),
      monthlySubscription: '${json['due_amount'] ?? ''}'.trim(),
      maximumBid: '${json['max_bid'] ?? ''}'.trim(),
      dividendInfo: '${json['div_info'] ?? ''}'.trim(),
      totalMembers: '${json['total_sub'] ?? ''}'.trim(),
      availableVacancies: '${json['vacancy'] ?? ''}'.trim(),
      duration: '${json['duration'] ?? ''}'.trim(),
      frequency: '${json['instl_type'] ?? 'Monthly'}'.trim(),
      startDate: '${json['start_date'] ?? ''}'.trim(),
      description: '${json['descr'] ?? ''}'.trim(),
      termsAndConditions: '${json['terms_and_cond'] ?? ''}'.trim(),
      contactInfo: '${json['contct_info'] ?? ''}'.trim(),
      tariffImageUrl: '${json['tarif_imge'] ?? ''}'.trim(),
      psoDate: '${json['pso_date'] ?? ''}'.trim(),
      psoNo: '${json['pso_no'] ?? ''}'.trim(),
      agrDate: '${json['agr_date'] ?? ''}'.trim(),
      agrNum: '${json['agr_num'] ?? ''}'.trim(),
      fdDate: '${json['fd_date'] ?? ''}'.trim(),
      fdNo: '${json['fd_no'] ?? ''}'.trim(),
      fdMaturity: '${json['fd_maturity'] ?? ''}'.trim(),
      fdAmount: '${json['fd_amount'] ?? ''}'.trim(),
      addedOn: '${json['added_on'] ?? ''}'.trim(),
      ownerName: '${owner['name'] ?? ''}'.trim(),
      ownerLogo: '${owner['logo'] ?? ''}'.trim(),
      ownerCity: '${owner['city'] ?? ''}'.trim(),
      ownerDistrict: '${owner['district'] ?? ''}'.trim(),
      ownerMobile:
          '${owner['mobile_no'] ?? owner['mobile'] ?? owner['phone'] ?? ''}'
              .trim(),
      isActive: !isInactive,
    );
  }

  String get displayLocation {
    final parts = <String>[];
    for (final candidate in [ownerCity, ownerDistrict]) {
      final t = candidate.trim();
      if (t.isNotEmpty &&
          !parts.any((p) => p.toLowerCase() == t.toLowerCase())) {
        parts.add(t);
      }
    }
    if (parts.isNotEmpty) return parts.join(', ');
    return branch.trim();
  }

  Map<String, dynamic> toChitPlanMap() {
    final formattedValue = formatIndianAmount(targetAmount);
    final rawInt = int.tryParse(targetAmount.replaceAll(',', '').trim()) ?? 0;
    final rawVacancy = int.tryParse(availableVacancies.trim()) ?? 0;
    final dur = durationDigits.isNotEmpty ? '$durationDigits Months' : '-';

    return {
      'id': id,
      'ledId': ledId,
      'ownerMobile': ownerMobile,
      'companyName':
          ownerName.isNotEmpty ? ownerName : (schemeName.isNotEmpty ? schemeName : '-'),
      'ownerName': ownerName,
      'ownerLogo': ownerLogo,
      'location': displayLocation.isNotEmpty ? displayLocation : '-',
      'amount': formattedValue != '-' ? '$formattedValue Chit' : '-',
      'chitValue': formattedValue,
      'dueAmount': formatIndianAmount(monthlySubscription),
      'maxBid': formatIndianAmount(maximumBid),
      'tickets': availableVacancies.isNotEmpty
          ? '$availableVacancies tickets left'
          : '',
      'category': chitType.isNotEmpty ? chitType : 'Monthly',
      'schemeName': schemeName,
      'chitType': chitType,
      'groupId': groupId,
      'branch': branch,
      'totalMembers': totalMembers,
      'vacancy': availableVacancies,
      'duration': dur,
      'frequency': frequency,
      'startDate': startDate,
      'description': description,
      'termsAndConditions': termsAndConditions,
      'contactInfo': contactInfo,
      'tariffImageUrl': tariffImageUrl,
      'psoDate': psoDate,
      'psoNo': psoNo,
      'agrDate': agrDate,
      'agrNum': agrNum,
      'fdDate': fdDate,
      'fdNo': fdNo,
      'fdMaturity': fdMaturity,
      'fdAmount': formatIndianAmount(fdAmount),
      'rawAmount': rawInt,
      'rawVacancy': rawVacancy,
    };
  }

  String get durationDigits {
    final match = RegExp(r'\d+').firstMatch(duration);
    return match?.group(0) ?? duration.trim();
  }

  /// Formats a raw numeric amount string using Indian comma grouping.
  static String formatIndianAmount(String raw) {
    final clean = raw.replaceAll(',', '').trim();
    if (clean.isEmpty) return '-';
    final parsed = int.tryParse(clean);
    if (parsed == null) return '₹ $raw';

    final s = parsed.abs().toString();
    if (s.length <= 3) {
      return '₹ ${parsed < 0 ? '-' : ''}$s';
    }
    final lastThree = s.substring(s.length - 3);
    var remaining = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (remaining.length > 2) {
      parts.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      parts.insert(0, remaining);
    }
    return '₹ ${parsed < 0 ? '-' : ''}${parts.join(',')},$lastThree';
  }

  ChitGroupModel copyWith({
    String? id,
    String? ledId,
    String? status,
    String? schemeName,
    String? chitType,
    String? groupId,
    String? branch,
    String? targetAmount,
    String? monthlySubscription,
    String? maximumBid,
    String? dividendInfo,
    String? totalMembers,
    String? availableVacancies,
    String? duration,
    String? frequency,
    String? startDate,
    String? description,
    String? termsAndConditions,
    String? contactInfo,
    String? tariffChartPath,
    String? tariffChartName,
    String? tariffImageUrl,
    String? psoDate,
    String? psoNo,
    String? agrDate,
    String? agrNum,
    String? fdDate,
    String? fdNo,
    String? fdMaturity,
    String? fdAmount,
    String? addedOn,
    String? ownerName,
    String? ownerLogo,
    String? ownerCity,
    String? ownerDistrict,
    String? ownerMobile,
    bool? isActive,
  }) {
    return ChitGroupModel(
      id: id ?? this.id,
      ledId: ledId ?? this.ledId,
      status: status ?? this.status,
      schemeName: schemeName ?? this.schemeName,
      chitType: chitType ?? this.chitType,
      groupId: groupId ?? this.groupId,
      branch: branch ?? this.branch,
      targetAmount: targetAmount ?? this.targetAmount,
      monthlySubscription: monthlySubscription ?? this.monthlySubscription,
      maximumBid: maximumBid ?? this.maximumBid,
      dividendInfo: dividendInfo ?? this.dividendInfo,
      totalMembers: totalMembers ?? this.totalMembers,
      availableVacancies: availableVacancies ?? this.availableVacancies,
      duration: duration ?? this.duration,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      description: description ?? this.description,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      contactInfo: contactInfo ?? this.contactInfo,
      tariffChartPath: tariffChartPath ?? this.tariffChartPath,
      tariffChartName: tariffChartName ?? this.tariffChartName,
      tariffImageUrl: tariffImageUrl ?? this.tariffImageUrl,
      psoDate: psoDate ?? this.psoDate,
      psoNo: psoNo ?? this.psoNo,
      agrDate: agrDate ?? this.agrDate,
      agrNum: agrNum ?? this.agrNum,
      fdDate: fdDate ?? this.fdDate,
      fdNo: fdNo ?? this.fdNo,
      fdMaturity: fdMaturity ?? this.fdMaturity,
      fdAmount: fdAmount ?? this.fdAmount,
      addedOn: addedOn ?? this.addedOn,
      ownerName: ownerName ?? this.ownerName,
      ownerLogo: ownerLogo ?? this.ownerLogo,
      ownerCity: ownerCity ?? this.ownerCity,
      ownerDistrict: ownerDistrict ?? this.ownerDistrict,
      ownerMobile: ownerMobile ?? this.ownerMobile,
      isActive: isActive ?? this.isActive,
    );
  }
}
