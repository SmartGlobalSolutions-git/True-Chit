import '../my_listing/chit_group_model.dart';

class EnquiryModel {
  final String id;
  final String chitId;
  final String enquiryBy;
  final String name;
  final String location;
  final String timeAgo;
  final String enquiryDate;
  final String mobileNumber;
  final String maskedMobileNumber;
  final String schemeEnquired;
  final String groupId;
  final String branch;
  final String chitValue;
  final String dueAmount;
  final String status; // 'New', 'Contacted', 'In Progress'
  final String customerMessage;
  final bool isBookmarked;

  const EnquiryModel({
    required this.id,
    this.chitId = '',
    this.enquiryBy = '',
    required this.name,
    this.location = '',
    required this.timeAgo,
    this.enquiryDate = '',
    this.mobileNumber = '',
    this.maskedMobileNumber = '',
    required this.schemeEnquired,
    required this.groupId,
    this.branch = '',
    this.chitValue = '',
    this.dueAmount = '',
    this.status = 'New',
    this.customerMessage = '',
    this.isBookmarked = false,
  });

  factory EnquiryModel.fromLeadJson(Map<String, dynamic> json) {
    final rawChit = json['chit'];
    final chit = rawChit is Map
        ? Map<String, dynamic>.from(rawChit)
        : const <String, dynamic>{};

    final mobile = '${json['mobile'] ?? ''}'.trim();
    final masked = _maskMobile(mobile);
    final addedOn = '${json['added_on'] ?? ''}'.trim();
    final rawStatus = '${json['status'] ?? ''}'.trim();

    return EnquiryModel(
      id: '${json['id'] ?? ''}'.trim(),
      chitId: '${json['chit_id'] ?? chit['id'] ?? ''}'.trim(),
      enquiryBy: '${json['enquiry_by'] ?? ''}'.trim(),
      name: '${json['name'] ?? ''}'.trim(),
      location: '${json['location'] ?? ''}'.trim(),
      timeAgo: _formatAddedOnShort(addedOn),
      enquiryDate: addedOn,
      mobileNumber: mobile,
      maskedMobileNumber: masked,
      schemeEnquired: '${chit['scheme_name'] ?? ''}'.trim(),
      groupId: '${chit['group_name'] ?? ''}'.trim(),
      branch: '${chit['branch'] ?? ''}'.trim(),
      chitValue: ChitGroupModel.formatIndianAmount('${chit['chit_value'] ?? ''}'),
      dueAmount: ChitGroupModel.formatIndianAmount('${chit['due_amount'] ?? ''}'),
      status: rawStatus.isNotEmpty ? rawStatus : 'New',
    );
  }

  static String _maskMobile(String mobile) {
    if (mobile.length <= 4) return mobile;
    final prefix = mobile.substring(0, 2);
    final suffix = mobile.substring(mobile.length - 3);
    return '$prefix••••$suffix';
  }

  static String _formatAddedOnShort(String addedOn) {
    if (addedOn.isEmpty) return '-';
    final parts = addedOn.split(' ');
    return parts.first;
  }

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'TC';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
