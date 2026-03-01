import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class ImageUtils {
  static final ImagePicker _picker = ImagePicker();

  /// Picks an image from [source] and opens the cropper with [lockAspectRatio].
  /// [cropStyle] can be rectangle (default) or circle.
  static Future<File?> pickAndCropImage({
    required BuildContext context,
    required ImageSource source,
    bool lockAspectRatio = false,
    CropStyle cropStyle = CropStyle.rectangle,
  }) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
      );

      if (pickedFile == null) return null;

      CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        compressFormat: ImageCompressFormat.png,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: lockAspectRatio,
            cropStyle: cropStyle,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            aspectRatioLockEnabled: lockAspectRatio,
            cropStyle: cropStyle,
          ),
        ],
      );

      if (cropped == null) return null;
      return File(cropped.path);
    } catch (e) {
      debugPrint("Pick & Crop Error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing image: $e')),
        );
      }
      return null;
    }
  }
}
