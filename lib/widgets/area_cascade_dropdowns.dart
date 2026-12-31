import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/area_dropdown.dart';
import 'tr_text.dart';

/// Cascading searchable dropdown fields for State -> District -> Area.
/// Selecting an Area automatically updates [pincodeController] with its pincode.
class AreaCascadeDropdowns extends StatefulWidget {
  final TextEditingController stateController;
  final TextEditingController districtController;
  final TextEditingController areaController;
  final TextEditingController pincodeController;
  final bool validateRequired;
  final bool showPrefixIcons;
  final String stateLabel;
  final String districtLabel;
  final String areaLabel;
  final double fieldSpacing;
  final Color fillColor;
  final Color borderColor;
  final double borderRadius;
  final Color labelColor;
  final FontWeight labelWeight;
  final double labelFontSize;
  final EdgeInsetsGeometry? contentPadding;

  const AreaCascadeDropdowns({
    super.key,
    required this.stateController,
    required this.districtController,
    required this.areaController,
    required this.pincodeController,
    this.validateRequired = false,
    this.showPrefixIcons = true,
    this.stateLabel = 'State',
    this.districtLabel = 'District',
    this.areaLabel = 'Area',
    this.fieldSpacing = 14,
    this.fillColor = const Color(0xFFF8FAFC),
    this.borderColor = const Color(0xFFE2E8F0),
    this.borderRadius = 12,
    this.labelColor = const Color(0xFF334155),
    this.labelWeight = FontWeight.w600,
    this.labelFontSize = 13,
    this.contentPadding,
  });

  @override
  State<AreaCascadeDropdowns> createState() => _AreaCascadeDropdownsState();
}

class _AreaCascadeDropdownsState extends State<AreaCascadeDropdowns> {
  List<AreaStateItem> _states = const [];
  List<AreaDistrictItem> _districts = const [];
  List<AreaLocationItem> _areas = const [];

  AreaStateItem? _selectedState;
  AreaDistrictItem? _selectedDistrict;
  AreaLocationItem? _selectedArea;

  bool _isLoadingStates = false;
  bool _isLoadingDistricts = false;
  bool _isLoadingAreas = false;
  bool _isInternalUpdate = false;
  int _syncVersion = 0;

  final GlobalKey<FormFieldState<String>> _stateFieldKey = GlobalKey();
  final GlobalKey<FormFieldState<String>> _districtFieldKey = GlobalKey();
  final GlobalKey<FormFieldState<String>> _areaFieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.stateController.addListener(_handleExternalControllerChange);
    widget.districtController.addListener(_handleExternalControllerChange);
    widget.areaController.addListener(_handleExternalControllerChange);
    _initializeAndSync();
  }

  @override
  void dispose() {
    widget.stateController.removeListener(_handleExternalControllerChange);
    widget.districtController.removeListener(_handleExternalControllerChange);
    widget.areaController.removeListener(_handleExternalControllerChange);
    super.dispose();
  }

  void _handleExternalControllerChange() {
    if (_isInternalUpdate) return;
    _syncSelectionsFromControllers();
  }

  Future<void> _initializeAndSync() async {
    await _loadStates();
    if (!mounted) return;
    await _syncSelectionsFromControllers();
  }

  Future<void> _loadStates({bool forceRefresh = false}) async {
    if (_isLoadingStates) return;
    setState(() => _isLoadingStates = true);
    final result = await AreaDropdownApi.fetchStates(forceRefresh: forceRefresh);
    if (!mounted) return;
    setState(() {
      _states = result.items;
      _isLoadingStates = false;
    });
  }

  Future<void> _loadDistricts(int stateId, {bool forceRefresh = false}) async {
    setState(() => _isLoadingDistricts = true);
    final result = await AreaDropdownApi.fetchDistricts(
      stateId: stateId,
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;
    setState(() {
      _districts = result.items;
      _isLoadingDistricts = false;
    });
  }

  Future<void> _loadAreas(
    int stateId,
    int districtId, {
    bool forceRefresh = false,
  }) async {
    setState(() => _isLoadingAreas = true);
    final result = await AreaDropdownApi.fetchAreas(
      stateId: stateId,
      districtId: districtId,
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;
    setState(() {
      _areas = result.items;
      _isLoadingAreas = false;
    });
  }

  Future<void> _syncSelectionsFromControllers() async {
    final version = ++_syncVersion;
    final stateText = widget.stateController.text.trim();
    final districtText = widget.districtController.text.trim();
    final areaText = widget.areaController.text.trim();

    if (_states.isEmpty) {
      await _loadStates();
      if (!mounted || version != _syncVersion) return;
    }

    final matchedState = _findMatch(
      _states,
      stateText,
      (item) => item.id,
      (item) => item.name,
    );

    if (matchedState == null) {
      setState(() {
        _selectedState = null;
        _selectedDistrict = null;
        _selectedArea = null;
        _districts = const [];
        _areas = const [];
      });
      _syncFieldValues();
      return;
    }

    if (stateText != '${matchedState.id}') {
      _setControllerText(widget.stateController, '${matchedState.id}');
    }

    if (_selectedState?.id != matchedState.id || _districts.isEmpty) {
      setState(() => _selectedState = matchedState);
      await _loadDistricts(matchedState.id);
      if (!mounted || version != _syncVersion) return;
    }

    final matchedDistrict = _findMatch(
      _districts,
      districtText,
      (item) => item.id,
      (item) => item.name,
    );

    if (matchedDistrict == null) {
      setState(() {
        _selectedDistrict = null;
        _selectedArea = null;
        _areas = const [];
      });
      _syncFieldValues();
      return;
    }

    if (districtText != '${matchedDistrict.id}') {
      _setControllerText(widget.districtController, '${matchedDistrict.id}');
    }

    if (_selectedDistrict?.id != matchedDistrict.id || _areas.isEmpty) {
      setState(() => _selectedDistrict = matchedDistrict);
      await _loadAreas(matchedState.id, matchedDistrict.id);
      if (!mounted || version != _syncVersion) return;
    }

    final matchedArea = _findMatch(
      _areas,
      areaText,
      (item) => item.id,
      (item) => item.name,
    );
    if (matchedArea != null && areaText != '${matchedArea.id}') {
      _setControllerText(widget.areaController, '${matchedArea.id}');
    }
    setState(() {
      _selectedArea = matchedArea;
    });
    _syncFieldValues();
  }

  T? _findMatch<T>(
    List<T> items,
    String query,
    int Function(T) idOf,
    String Function(T) nameOf,
  ) {
    final clean = query.trim();
    if (clean.isEmpty) return null;
    final parsedId = int.tryParse(clean);
    if (parsedId != null && parsedId > 0) {
      for (final item in items) {
        if (idOf(item) == parsedId) return item;
      }
    }
    final lower = clean.toLowerCase();
    for (final item in items) {
      if (nameOf(item).trim().toLowerCase() == lower) {
        return item;
      }
    }
    return null;
  }

  void _syncFieldValues() {
    _stateFieldKey.currentState?.didChange(widget.stateController.text.trim());
    _districtFieldKey.currentState
        ?.didChange(widget.districtController.text.trim());
    _areaFieldKey.currentState?.didChange(widget.areaController.text.trim());
  }

  void _setControllerText(TextEditingController controller, String value) {
    _isInternalUpdate = true;
    try {
      controller.text = value;
    } finally {
      _isInternalUpdate = false;
    }
  }

  Future<void> _onSelectState() async {
    if (_states.isEmpty && !_isLoadingStates) {
      await _loadStates(forceRefresh: true);
    }
    if (!mounted) return;
    if (_states.isEmpty) {
      _showLoadError('Unable to load states. Please check your connection.');
      return;
    }

    final picked = await _showSearchablePicker<AreaStateItem>(
      title: 'Select ${widget.stateLabel}',
      searchHint: 'Search state',
      items: _states,
      selectedId: _selectedState?.id,
      idOf: (e) => e.id,
      labelOf: (e) => e.name,
    );
    if (picked == null || !mounted) return;

    final changed = _selectedState?.id != picked.id;
    final stateIdStr = '${picked.id}';
    _setControllerText(widget.stateController, stateIdStr);
    _stateFieldKey.currentState?.didChange(stateIdStr);

    if (changed) {
      _setControllerText(widget.districtController, '');
      _setControllerText(widget.areaController, '');
      _setControllerText(widget.pincodeController, '');
      _districtFieldKey.currentState?.didChange('');
      _areaFieldKey.currentState?.didChange('');
      setState(() {
        _selectedState = picked;
        _selectedDistrict = null;
        _selectedArea = null;
        _districts = const [];
        _areas = const [];
      });
      await _loadDistricts(picked.id);
    }
  }

  Future<void> _onSelectDistrict() async {
    final state = _selectedState;
    if (state == null) {
      _showInfoMessage('Please select state first.');
      return;
    }
    if (_districts.isEmpty && !_isLoadingDistricts) {
      await _loadDistricts(state.id, forceRefresh: true);
    }
    if (!mounted) return;
    if (_districts.isEmpty) {
      _showLoadError('No districts found for ${state.name}.');
      return;
    }

    final picked = await _showSearchablePicker<AreaDistrictItem>(
      title: 'Select ${widget.districtLabel}',
      searchHint: 'Search district',
      items: _districts,
      selectedId: _selectedDistrict?.id,
      idOf: (e) => e.id,
      labelOf: (e) => e.name,
    );
    if (picked == null || !mounted) return;

    final changed = _selectedDistrict?.id != picked.id;
    final districtIdStr = '${picked.id}';
    _setControllerText(widget.districtController, districtIdStr);
    _districtFieldKey.currentState?.didChange(districtIdStr);

    if (changed) {
      _setControllerText(widget.areaController, '');
      _setControllerText(widget.pincodeController, '');
      _areaFieldKey.currentState?.didChange('');
      setState(() {
        _selectedDistrict = picked;
        _selectedArea = null;
        _areas = const [];
      });
      await _loadAreas(state.id, picked.id);
    }
  }

  Future<void> _onSelectArea() async {
    final state = _selectedState;
    final district = _selectedDistrict;
    if (state == null) {
      _showInfoMessage('Please select state first.');
      return;
    }
    if (district == null) {
      _showInfoMessage('Please select district first.');
      return;
    }
    if (_areas.isEmpty && !_isLoadingAreas) {
      await _loadAreas(state.id, district.id, forceRefresh: true);
    }
    if (!mounted) return;
    if (_areas.isEmpty) {
      _showLoadError('No areas found for ${district.name}.');
      return;
    }

    final picked = await _showSearchablePicker<AreaLocationItem>(
      title: 'Select ${widget.areaLabel}',
      searchHint: 'Search area or pincode',
      items: _areas,
      selectedId: _selectedArea?.id,
      idOf: (e) => e.id,
      labelOf: (e) => e.name,
      subtitleOf: (e) => e.pincode.isNotEmpty ? 'PIN: ${e.pincode}' : null,
      filterMatches: (e, query) =>
          e.name.toLowerCase().contains(query) ||
          e.pincode.toLowerCase().contains(query),
    );
    if (picked == null || !mounted) return;

    final areaIdStr = '${picked.id}';
    _setControllerText(widget.areaController, areaIdStr);
    _areaFieldKey.currentState?.didChange(areaIdStr);
    if (picked.pincode.isNotEmpty) {
      _setControllerText(widget.pincodeController, picked.pincode);
    }
    setState(() {
      _selectedArea = picked;
    });
  }

  void _showInfoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TrText(message, style: GoogleFonts.inter(fontSize: 13.sp)),
        backgroundColor: const Color(0xFF15468D),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLoadError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TrText(message, style: GoogleFonts.inter(fontSize: 13.sp)),
        backgroundColor: const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<T?> _showSearchablePicker<T>({
    required String title,
    required String searchHint,
    required List<T> items,
    required int? selectedId,
    required int Function(T) idOf,
    required String Function(T) labelOf,
    String? Function(T)? subtitleOf,
    bool Function(T, String query)? filterMatches,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final cleanQuery = searchQuery.trim().toLowerCase();
            final filtered = cleanQuery.isEmpty
                ? items
                : items.where((item) {
                    if (filterMatches != null) {
                      return filterMatches(item, cleanQuery);
                    }
                    return labelOf(item).toLowerCase().contains(cleanQuery);
                  }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.72,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 12.h, 10.w, 8.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: TrText(
                              title,
                              style: GoogleFonts.inter(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: Icon(
                              Icons.close_rounded,
                              size: 22.sp,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: TextField(
                        autofocus: false,
                        onChanged: (val) {
                          setModalState(() => searchQuery = val);
                        },
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          color: const Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: context.tr(searchHint),
                          hintStyle: GoogleFonts.inter(
                            fontSize: 13.5.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 20.sp,
                            color: const Color(0xFF64748B),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 11.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: Color(0xFF15468D),
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: TrText(
                                'No results found',
                                style: GoogleFonts.inter(
                                  fontSize: 13.5.sp,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: EdgeInsets.symmetric(vertical: 6.h),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                color: Color(0xFFF1F5F9),
                              ),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                final isSelected = selectedId != null &&
                                    idOf(item) == selectedId;
                                final subtitle = subtitleOf?.call(item);

                                return ListTile(
                                  onTap: () =>
                                      Navigator.pop(sheetContext, item),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 18.w,
                                    vertical: 2.h,
                                  ),
                                  title: Text(
                                    labelOf(item),
                                    style: GoogleFonts.inter(
                                      fontSize: 14.sp,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? const Color(0xFF15468D)
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  subtitle: subtitle != null
                                      ? Text(
                                          subtitle,
                                          style: GoogleFonts.inter(
                                            fontSize: 12.sp,
                                            color: const Color(0xFF64748B),
                                          ),
                                        )
                                      : null,
                                  trailing: isSelected
                                      ? Icon(
                                          Icons.check_circle_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF15468D),
                                        )
                                      : null,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _displayTextForSelection({
    required String? selectedName,
    required String controllerText,
    required bool isLoading,
  }) {
    if (selectedName != null && selectedName.trim().isNotEmpty) {
      return selectedName;
    }
    final raw = controllerText.trim();
    if (raw.isEmpty) return '';
    // Avoid flashing raw numeric IDs while the lookup list is still loading.
    if (int.tryParse(raw) != null) {
      return isLoading ? 'Loading...' : '';
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final stateDisplay = _displayTextForSelection(
      selectedName: _selectedState?.name,
      controllerText: widget.stateController.text,
      isLoading: _isLoadingStates,
    );
    final districtDisplay = _displayTextForSelection(
      selectedName: _selectedDistrict?.name,
      controllerText: widget.districtController.text,
      isLoading: _isLoadingDistricts || _isLoadingStates,
    );
    final areaDisplay = _displayTextForSelection(
      selectedName: _selectedArea?.name,
      controllerText: widget.areaController.text,
      isLoading: _isLoadingAreas || _isLoadingDistricts || _isLoadingStates,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. State Dropdown
        _buildLabel(widget.stateLabel),
        SizedBox(height: 6.h),
        _buildDropdownField(
          fieldKey: _stateFieldKey,
          initialValue: widget.stateController.text.trim(),
          displayText: stateDisplay,
          hintText: 'Select state',
          prefixIcon: Icons.map_outlined,
          isLoading: _isLoadingStates,
          enabled: true,
          onTap: _onSelectState,
          validator: widget.validateRequired
              ? (val) => (val == null || val.trim().isEmpty)
                    ? 'Please select state'
                    : null
              : null,
        ),

        SizedBox(height: widget.fieldSpacing.h),

        // 2. District Dropdown
        _buildLabel(widget.districtLabel),
        SizedBox(height: 6.h),
        _buildDropdownField(
          fieldKey: _districtFieldKey,
          initialValue: widget.districtController.text.trim(),
          displayText: districtDisplay,
          hintText: _selectedState == null
              ? 'Select state first'
              : 'Select district',
          prefixIcon: Icons.location_city_outlined,
          isLoading: _isLoadingDistricts,
          enabled: _selectedState != null ||
              widget.districtController.text.trim().isNotEmpty,
          onTap: _onSelectDistrict,
          validator: widget.validateRequired
              ? (val) => (val == null || val.trim().isEmpty)
                    ? 'Please select district'
                    : null
              : null,
        ),

        SizedBox(height: widget.fieldSpacing.h),

        // 3. Area Dropdown
        _buildLabel(widget.areaLabel),
        SizedBox(height: 6.h),
        _buildDropdownField(
          fieldKey: _areaFieldKey,
          initialValue: widget.areaController.text.trim(),
          displayText: areaDisplay,
          hintText: _selectedDistrict == null
              ? 'Select district first'
              : 'Select area',
          prefixIcon: Icons.location_on_outlined,
          isLoading: _isLoadingAreas,
          enabled: _selectedDistrict != null ||
              widget.areaController.text.trim().isNotEmpty,
          onTap: _onSelectArea,
          validator: widget.validateRequired
              ? (val) => (val == null || val.trim().isEmpty)
                    ? 'Please select area'
                    : null
              : null,
        ),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return RichText(
      text: TextSpan(
        text: context.tr(label),
        style: GoogleFonts.inter(
          fontSize: widget.labelFontSize.sp,
          fontWeight: widget.labelWeight,
          color: widget.labelColor,
        ),
        children: widget.validateRequired
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildDropdownField({
    required GlobalKey<FormFieldState<String>> fieldKey,
    required String initialValue,
    required String displayText,
    required String hintText,
    required IconData prefixIcon,
    required bool isLoading,
    required bool enabled,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    final hasValue = displayText.isNotEmpty;
    final padding = widget.contentPadding ??
        EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h);

    return FormField<String>(
      key: fieldKey,
      initialValue: initialValue,
      validator: validator,
      builder: (fieldState) {
        final hasError = fieldState.hasError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(widget.borderRadius.r),
              child: Container(
                width: double.infinity,
                padding: padding,
                decoration: BoxDecoration(
                  color: enabled
                      ? widget.fillColor
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(widget.borderRadius.r),
                  border: Border.all(
                    color: hasError
                        ? const Color(0xFFDC2626)
                        : widget.borderColor,
                    width: hasError ? 1.2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    if (widget.showPrefixIcons) ...[
                      Icon(
                        prefixIcon,
                        size: 19.sp,
                        color: const Color(0xFF64748B),
                      ),
                      SizedBox(width: 10.w),
                    ],
                    Expanded(
                      child: hasValue
                          ? Text(
                              displayText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0F172A),
                              ),
                            )
                          : TrText(
                              hintText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13.5.sp,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                    ),
                    SizedBox(width: 8.w),
                    if (isLoading)
                      SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF15468D),
                        ),
                      )
                    else
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20.sp,
                        color: enabled
                            ? const Color(0xFF475569)
                            : const Color(0xFF94A3B8),
                      ),
                  ],
                ),
              ),
            ),
            if (hasError && (fieldState.errorText ?? '').isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 6.h, left: 12.w),
                child: TrText(
                  fieldState.errorText!,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
