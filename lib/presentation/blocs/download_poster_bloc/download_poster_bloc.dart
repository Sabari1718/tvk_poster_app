import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:tvk_poster/core/service/poster_generator_service.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

part 'download_poster_event.dart';
part 'download_poster_state.dart';

class DownloadPosterBloc
    extends Bloc<DownloadPosterEvent, DownloadPosterState> {
  String? _savedFilePath;

  DownloadPosterBloc() : super(DownloadPosterInitial()) {
    on<DownloadButtonClickEvent>(_onDownloadButtonClick);
    on<ShareButtonClickEvent>(_onShareButtonClick);
    on<OpenImageEvent>(_onOpenImage);
  }

  /// ---------------- DOWNLOAD ----------------
  Future<void> _onDownloadButtonClick(
      DownloadButtonClickEvent event,
      Emitter<DownloadPosterState> emit,
      ) async {
    try {
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) {
          emit(
            PosterDownloadPermissionDenied(
              'Permission denied. Please grant permission to save images.',
            ),
          );
          return;
        }
      }

      emit(DownloadPosterLoading());

      final Uint8List? posterBytes = await _getPosterBytes(event);
      if (posterBytes == null) {
        emit(DownloadPosterFailure(errorMessage: 'Failed to load poster data'));
        return;
      }

      Uint8List? finalBytes;
      if (event.frameUrl != null && event.frameUrl!.isNotEmpty) {
        finalBytes = await FrameGeneratorService.compositePosterWithFrame(
          posterBytes: posterBytes,
          frameUrl: event.frameUrl!,
          overlayImages: event.overlayImages,
        );
      } else {
        finalBytes = posterBytes;
      }

      if (finalBytes == null) {
        emit(DownloadPosterFailure(errorMessage: 'Failed to process image'));
        return;
      }

      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/poster_${DateTime.now().millisecondsSinceEpoch}.png';

      final file = File(filePath);
      await file.writeAsBytes(finalBytes);

      await Gal.putImage(filePath);

      _savedFilePath = filePath;

      emit(
        DownloadPosterSuccess(
          message: '✅ Image saved successfully!',
          savedFilePath: filePath,
        ),
      );
    } catch (e) {
      emit(
        DownloadPosterFailure(
          errorMessage: 'Unexpected error: $e',
        ),
      );
    }
  }

  /// ---------------- SHARE (MODIFIED ONLY THIS PART) ----------------
  Future<void> _onShareButtonClick(
      ShareButtonClickEvent event,
      Emitter<DownloadPosterState> emit,
      ) async {
    try {
      emit(DownloadPosterLoading());

      // 🔥 Instead of actual sharing,
      // just trigger subscription navigation
      emit(PosterShareSuccess('Go to subscription'));
    } catch (e) {
      emit(
        DownloadPosterFailure(
          errorMessage: 'Failed to redirect: $e',
        ),
      );
    }
  }

  /// ---------------- GET POSTER BYTES ----------------
  Future<Uint8List?> _getPosterBytes(
      DownloadButtonClickEvent event,
      ) async {
    if (event.editedImageBytes != null) {
      return event.editedImageBytes;
    }

    if (event.croppedFile != null) {
      return event.croppedFile!.readAsBytes();
    }

    if (event.imageUrl != null && event.imageUrl!.isNotEmpty) {
      try {
        final response =
        await HttpClient().getUrl(Uri.parse(event.imageUrl!));
        final request = await response;
        final finalResponse = await request.close();
        final bytes =
        await consolidateHttpClientResponseBytes(finalResponse);
        return bytes;
      } catch (_) {
        return null;
      }
    }

    if (event.globalKey != null) {
      return _captureImage(event.globalKey!);
    }

    return null;
  }

  /// ---------------- CAPTURE IMAGE ----------------
  Future<Uint8List?> _captureImage(GlobalKey key) async {
    try {
      final context = key.currentContext;
      if (context == null) return null;

      final boundary = context.findRenderObject();
      if (boundary == null || boundary is! RenderRepaintBoundary) return null;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// ---------------- OPEN IMAGE ----------------
  FutureOr<void> _onOpenImage(
      OpenImageEvent event,
      Emitter<DownloadPosterState> emit,
      ) async {
    if (_savedFilePath != null &&
        File(_savedFilePath!).existsSync()) {
      await OpenFilex.open(_savedFilePath!);
    } else {
      emit(ImageOpenError('⚠️ File not found.'));
    }
  }
}