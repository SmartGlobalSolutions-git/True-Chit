import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/common_form_api.dart';

/// Displays uploaded document/image previews arranged horizontally line by line
/// inside an upload container.
class UploadedFilesWrap extends StatelessWidget {
  final List<String> localPaths;
  final List<String> remoteUrls;
  final List<String> fileNames;
  final void Function(int index)? onRemoveLocalFile;

  const UploadedFilesWrap({
    super.key,
    required this.localPaths,
    required this.remoteUrls,
    required this.fileNames,
    this.onRemoveLocalFile,
  });

  bool _isImageDocument({
    String? fileName,
    String? filePath,
    String? fileUrl,
  }) {
    final target = (fileName ?? filePath ?? fileUrl ?? '').toLowerCase();
    if (target.startsWith('data:image/')) return true;
    return target.endsWith('.jpg') ||
        target.endsWith('.jpeg') ||
        target.endsWith('.png') ||
        target.endsWith('.webp');
  }

  @override
  Widget build(BuildContext context) {
    final hasLocalFiles = localPaths.isNotEmpty;
    final itemCount = hasLocalFiles ? localPaths.length : remoteUrls.length;
    if (itemCount == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        const Divider(height: 1, color: Color(0xFFE2E8F0)),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: List.generate(itemCount, (i) {
            final filePath = hasLocalFiles ? localPaths[i] : null;
            final fileUrl = hasLocalFiles ? null : remoteUrls[i];
            final fallbackSource = filePath ?? fileUrl ?? '';
            final rawName = i < fileNames.length ? fileNames[i].trim() : '';
            final displayName = rawName.isNotEmpty
                ? rawName
                : CommonFormApi.extractFileName(
                    fallbackSource,
                    fallback: 'Uploaded file',
                  );

            return _buildFileCard(
              displayName: displayName,
              filePath: filePath,
              fileUrl: fileUrl,
              onRemove: (hasLocalFiles && onRemoveLocalFile != null)
                  ? () => onRemoveLocalFile!(i)
                  : null,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildFileCard({
    required String displayName,
    required String? filePath,
    required String? fileUrl,
    VoidCallback? onRemove,
  }) {
    final isImage = _isImageDocument(
      fileName: displayName,
      filePath: filePath,
      fileUrl: fileUrl,
    );
    final isPdf = displayName.toLowerCase().endsWith('.pdf');
    final source = (filePath != null && filePath.trim().isNotEmpty)
        ? filePath.trim()
        : (fileUrl?.trim() ?? '');

    Widget preview;
    if (isImage && source.isNotEmpty) {
      if (filePath != null &&
          filePath.trim().isNotEmpty &&
          !kIsWeb &&
          !source.startsWith('data:') &&
          !source.startsWith('http')) {
        preview = Image.file(
          File(source),
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.image_outlined,
            size: 24.sp,
            color: const Color(0xFF006579),
          ),
        );
      } else {
        preview = Image.network(
          source,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.image_outlined,
            size: 24.sp,
            color: const Color(0xFF006579),
          ),
        );
      }
    } else {
      preview = Container(
        color: isPdf ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF9),
        alignment: Alignment.center,
        child: Icon(
          isPdf ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_outlined,
          size: 26.sp,
          color: isPdf ? const Color(0xFFDC2626) : const Color(0xFF006579),
        ),
      );
    }

    return SizedBox(
      width: 76.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 76.w,
                height: 68.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: preview,
              ),
              if (onRemove != null)
                Positioned(
                  top: -6.h,
                  right: -6.w,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 20.w,
                      height: 20.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close_rounded,
                        size: 12.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 5.h),
          Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}
