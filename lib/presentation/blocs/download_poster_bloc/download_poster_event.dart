part of 'download_poster_bloc.dart';

@immutable
sealed class DownloadPosterEvent {}

final class DownloadButtonClickEvent extends DownloadPosterEvent {
  final String? imageUrl;
  final Uint8List? editedImageBytes;
  final File? croppedFile;
  final GlobalKey? globalKey;
  final String? frameUrl;
  final List<String>? overlayImages; // New

  DownloadButtonClickEvent({
    this.imageUrl,
    this.editedImageBytes,
    this.croppedFile,
    this.globalKey,
    this.frameUrl,
    this.overlayImages,
  });
}

final class OpenImageEvent extends DownloadPosterEvent {}

final class ShareButtonClickEvent extends DownloadPosterEvent {
  final GlobalKey globalKey;
  final bool needsWatermark;
  final String? frameUrl;
  final String? imageUrl;
  final Uint8List? editedImageBytes;
  final File? croppedFile;
  final List<String>? overlayImages; // New

  ShareButtonClickEvent({
    required this.globalKey,
    required this.needsWatermark,
    this.frameUrl,
    this.imageUrl,
    this.editedImageBytes,
    this.croppedFile,
    this.overlayImages,
  });
}
