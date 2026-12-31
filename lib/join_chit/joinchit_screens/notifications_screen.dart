import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'chit_group_details_screen.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class NotificationItem {
  final String id;
  final String section; // 'TODAY', 'YESTERDAY', '5 NOV'
  final String title;
  final String content;
  final String time;
  bool isUnread;

  NotificationItem({
    required this.id,
    required this.section,
    required this.title,
    required this.content,
    required this.time,
    required this.isUnread,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All'; // 'All' or 'Unread'

  late List<NotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = [
      NotificationItem(
        id: '1',
        section: 'TODAY',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '2m ago',
        isUnread: true,
      ),
      NotificationItem(
        id: '2',
        section: 'TODAY',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '10m ago',
        isUnread: true,
      ),
      NotificationItem(
        id: '3',
        section: 'TODAY',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '1h ago',
        isUnread: true,
      ),
      NotificationItem(
        id: '4',
        section: 'YESTERDAY',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '1d ago',
        isUnread: false,
      ),
      NotificationItem(
        id: '5',
        section: 'YESTERDAY',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '1d ago',
        isUnread: false,
      ),
      NotificationItem(
        id: '6',
        section: '5 NOV',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '5 NOV',
        isUnread: false,
      ),
      NotificationItem(
        id: '7',
        section: '5 NOV',
        title: 'New Chit Group Added',
        content: 'Sri Lakshmi Chits Pvt. Ltd. has added a new 1,00,000 chit group in Coimbatore.',
        time: '10m ago',
        isUnread: false,
      ),
    ];
  }

  int get _unreadCount => _notifications.where((n) => n.isUnread).length;

  List<NotificationItem> get _displayedNotifications {
    if (_selectedFilter == 'Unread') {
      return _notifications.where((n) => n.isUnread).toList();
    }
    return _notifications;
  }

  void _clearAll() {
    setState(() {
      for (final n in _notifications) {
        n.isUnread = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TrText(
          'All notifications marked as read',
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF15468D),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Group displayed notifications by section
    final displayed = _displayedNotifications;
    final sections = <String>[];
    for (final item in displayed) {
      if (!sections.contains(item.section)) {
        sections.add(item.section);
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: const Color(0xFF172B4D),
          ),
        ),
        title: TrText(
          'Notifications',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: _clearAll,
            child: TrText(
              'Clear All',
              style: GoogleFonts.inter(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2166C5),
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFD0D3D7),
            height: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Pills Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  _buildFilterPill('All', 'All'),
                  SizedBox(width: 12.w),
                  _buildFilterPill('Unread', 'Unread ($_unreadCount)'),
                ],
              ),
            ),

            // Notifications List
            Expanded(
              child: displayed.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 48.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          SizedBox(height: 12.h),
                          TrText(
                            'No notifications found',
                            style: GoogleFonts.inter(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF647995),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                      itemCount: sections.length,
                      itemBuilder: (context, index) {
                        final sectionTitle = sections[index];
                        final itemsInSection =
                            displayed.where((n) => n.section == sectionTitle).toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: index == 0 ? 0 : 16.h, bottom: 10.h),
                              child: TrText(
                                sectionTitle,
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF647995),
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            ...itemsInSection.map((item) => Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: _buildNotificationCard(item),
                                )),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill(String filterKey, String label) {
    final isSelected = _selectedFilter == filterKey;

    if (isSelected) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22.r),
          gradient: const LinearGradient(
            begin: Alignment(-0.88, -0.47),
            end: Alignment(0.88, 0.47),
            colors: [
              Color(0xFF1E64C8),
              Color(0xFF174C99),
            ],
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _selectedFilter = filterKey),
            borderRadius: BorderRadius.circular(22.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 8.h),
              child: TrText(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: const Color(0xFFC5CBD9),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedFilter = filterKey),
          borderRadius: BorderRadius.circular(22.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: TrText(
              label,
              style: GoogleFonts.inter(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF15468D),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem item) {
    final isUnread = item.isUnread;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFFEAF3FF) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            offset: Offset(0, 2),
            blurRadius: 12,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            item.isUnread = false;
          });
          Navigator.push(
            context,
            SmoothPageRoute(
              builder: (context) => const ChitGroupDetailsScreen(
                chitData: {
                  'chitAmount': '1,00,000',
                  'groupName': 'Sri Lakshmi Chits Pvt. Ltd.',
                  'location': 'Coimbatore, Tamil Nadu',
                },
              ),
            ),
          );
        },
        child: Stack(
          children: [
            // Left Indicator Strip for Unread
            if (isUnread)
              Positioned(
                left: 0,
                top: 14.h,
                bottom: 14.h,
                child: Container(
                  width: 4.5.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2166C5),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(3.r),
                      bottomRight: Radius.circular(3.r),
                    ),
                  ),
                ),
              ),

            // Card Content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Space for left indicator
                  if (isUnread) SizedBox(width: 4.w),

                  // Sri Lakshmi logo in circular container
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(4.r),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/joinchit/sri_lashmi.png',
                      width: 32.w,
                      height: 32.w,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(width: 12.w),

                  // Information Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title + Time + Unread Dot
                        Row(
                          children: [
                            Expanded(
                              child: TrText(
                                item.title,
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF142D50),
                                ),
                              ),
                            ),
                            TrText(
                              item.time,
                              style: GoogleFonts.inter(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF647995),
                              ),
                            ),
                            if (isUnread) ...[
                              SizedBox(width: 6.w),
                              Container(
                                width: 6.5.w,
                                height: 6.5.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2166C5),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),

                        SizedBox(height: 5.h),

                        // Content description
                        TrText(
                          item.content,
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF5A6E85),
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
