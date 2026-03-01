// product_post_bloc.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';

part 'product_post_event.dart';
part 'product_post_state.dart';

class ProductPostBloc extends Bloc<ProductPostEvent, ProductPostState> {
  String? _savedFilePath;
  File? _userImage;

  ProductPostBloc() : super( ProductPostInitial()) {
    on<ProductPostDownloadBtnClicked>(_onProductPostDownloadBtnClicked);
    on<OpenImageEvent>(_onOpenImageEvent);
    on<ProductPostTopAddPhotoBtnClicked>(_onProductPostTopAddPhotoBtnClicked);
  }

  Future<void> _onProductPostDownloadBtnClicked(
      ProductPostDownloadBtnClicked event,
      Emitter<ProductPostState> emit,
      ) async {
    try {
      final hasPermission = await _requestPermission();
      if (!hasPermission) {
        emit(
          ProductPostPermissionDenied(
            message: 'Permission denied. Please grant permission to save images.',
          ),
        );
        return;
      }

      emit( ProductPostLoading());

      // Capture widget
      final boundary = event.previewContainer.currentContext!.findRenderObject()
      as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        emit( ProductPostFailure(message: 'Failed to capture poster image ❌'));
        return;
      }
      final pngBytes = byteData.buffer.asUint8List();

      // Save to temp file
      final tempDir = Directory.systemTemp;
      final filePath =
          '${tempDir.path}/my_poster_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = await File(filePath).writeAsBytes(pngBytes);

      // Save to gallery
      final result = await GallerySaver.saveImage(
        file.path,
        albumName: "my_poster_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (result == true) {
        _savedFilePath = filePath;
        emit( ProductPostSuccess(message: 'Poster saved to gallery ✅'));
      } else {
        emit( ProductPostFailure(message: 'Failed to save poster ❌'));
      }
    } catch (e) {
      emit(ProductPostFailure(message: 'Error saving poster: $e ❌'));
    }
  }

  Future<void> _onOpenImageEvent(
      OpenImageEvent event,
      Emitter<ProductPostState> emit,
      ) async {
    if (_savedFilePath != null && File(_savedFilePath!).existsSync()) {
      await OpenFilex.open(_savedFilePath!);
    } else {
      emit( ImageOpenError(message: '⚠️ File not found.'));
    }
  }

  Future<void> _onProductPostTopAddPhotoBtnClicked(
      ProductPostTopAddPhotoBtnClicked event,
      Emitter<ProductPostState> emit,
      ) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        _userImage = File(picked.path);
        emit(ProductPostImagePicked(userImage: _userImage));
      } else {
        emit( ProductPostImagePicked(userImage: null));
      }
    } catch (e) {
      emit(ProductPostFailure(message: 'Error picking image: $e ❌'));
    }
  }

  // Permissions are now handled by the system picker or not needed for app-private storage/cache
  Future<bool> _requestPermission() async {
    return true;
  }

  // Getter for userImage (optional, if needed in UI)
  File? get userImage => _userImage;
}