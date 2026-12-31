import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

/// Helper for cropping selected profile and company logo images into a circle.
class ProfileImageCropHelper {
  ProfileImageCropHelper._();

  /// Opens a 1:1 circular crop UI for [sourcePath] and returns the cropped
  /// file path, or `null` if the user cancels cropping.
  static Future<String?> cropCircleImage(
    String sourcePath, {
    String toolbarTitle = 'Crop Profile Photo',
  }) async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return sourcePath;
    }

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: toolbarTitle,
          toolbarColor: const Color(0xFF15468D),
          toolbarWidgetColor: Colors.white,
          statusBarLight: false,
          activeControlsWidgetColor: const Color(0xFF15468D),
          cropStyle: CropStyle.circle,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          hideBottomControls: true,
          showCropGrid: false,
        ),
        IOSUiSettings(
          title: toolbarTitle,
          cropStyle: CropStyle.circle,
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );

    return croppedFile?.path;
  }
}
