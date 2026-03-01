import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';

class PosterSection extends StatelessWidget {
  final bool isTablet;
  final VoidCallback? onPressed;
  final String imageUrl;
  final String? frameUrl;
  final VoidCallback? onPressedEditFrame;
  final bool showFrame;

  const PosterSection({
    super.key,
    required this.isTablet,
    required this.imageUrl,
    this.frameUrl,
    this.onPressed,
    this.onPressedEditFrame,
    this.showFrame = true,
  });

  @override
  Widget build(BuildContext context) {
    double imageHeight = isTablet ? 400 : 380;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: imageHeight,
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              /// 🔥 Frame overlay only if showFrame = true
              if (showFrame &&
                  frameUrl != null &&
                  frameUrl!.isNotEmpty)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: frameUrl!.startsWith('http')
                        ? Image.network(
                      frameUrl!,
                      fit: BoxFit.contain,
                    )
                        : Image.file(
                      File(frameUrl!),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class PosterSectionn extends StatelessWidget {
  final bool isTablet;
  final VoidCallback? onPressed;
  final String imageUrl;
  final ui.Image? frameUrl;

  const PosterSectionn({
    super.key,
    required this.isTablet,
    required this.frameUrl,
    required this.imageUrl,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    double imageHeight = isTablet ? 400 : 380;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: imageHeight,
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: RawImage(image: frameUrl),
            ),
          ],
        ),
      ),
    );
  }
}

class PosterSectionWithActionBtn extends StatelessWidget {
  const PosterSectionWithActionBtn({
    super.key,
    required this.isTablet,
    this.onPressed,
    this.imageUrl,
    required this.screenWidth,
    this.editBtnOnPressed,
    this.editedImageBytes,
    required this.isFilePost,
    this.fileImage,
    this.frameUrl,
    this.globalKey,
    this.isNeedEdit = false,
    this.onSharePressed,
    this.overlayImages,
  });

  final bool isTablet;
  final bool isFilePost;
  final VoidCallback? onPressed;
  final VoidCallback? onSharePressed;
  final File? fileImage;
  final String? imageUrl;
  final double screenWidth;
  final VoidCallback? editBtnOnPressed;
  final Uint8List? editedImageBytes;
  final String? frameUrl;
  final GlobalKey? globalKey;
  final bool isNeedEdit;
  final List<String>? overlayImages;

  @override
  Widget build(BuildContext context) {
    const double designSize = 1024.0;
    // Use full width for poster area height so image shows at full size (same as edit frame)
    final double posterAreaHeight = screenWidth;
    double buttonHeight = isTablet ? 60 : 50;
    double buttonFontSize = isTablet ? 18 : 16;

    // Frame banner height below poster (same ratio as edit frame: ~220/1024)
    final double frameBannerHeight = screenWidth * (220 / 1024);

    return Column(
      children: [
        Container(
          padding: EdgeInsets.zero,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: RepaintBoundary(
            key: globalKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Poster fills container – no white border (cover + clip)
                ClipRect(
                  child: SizedBox(
                    width: double.infinity,
                    height: posterAreaHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned.fill(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            child: Builder(
                              builder: (context) {
                                if (editedImageBytes != null) {
                                  return Image.memory(
                                    editedImageBytes!,
                                    fit: BoxFit.cover,
                                    width: designSize,
                                    height: designSize,
                                    gaplessPlayback: true,
                                  );
                                }

                                if (isFilePost && fileImage != null) {
                                  return Image.file(
                                    fileImage!,
                                    fit: BoxFit.cover,
                                    width: designSize,
                                    height: designSize,
                                  );
                                }

                                if (imageUrl != null && imageUrl!.isNotEmpty) {
                                  return CachedNetworkImage(
                                    imageUrl: imageUrl!,
                                    width: designSize,
                                    height: designSize,
                                    fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: designSize,
                                    height: designSize,
                                    color: Colors.grey.shade200,
                                    alignment: Alignment.center,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    width: designSize,
                                    height: designSize,
                                    alignment: Alignment.center,
                                    color: Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.error,
                                      color: Colors.red,
                                    ),
                                  ),
                                );
                              }

                              return SizedBox(
                                width: designSize,
                                height: designSize,
                                child: Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image, size: 80),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      if (overlayImages != null &&
                          overlayImages!.isNotEmpty)
                        Positioned.fill(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              double scale =
                                  constraints.maxWidth / 1024.0;

                              final List<Map<String, double>> configs = [
                                {'x': 20, 'y': 20, 'size': 150},
                                {'x': 180, 'y': 35, 'size': 120},
                                {'x': 310, 'y': 57.5, 'size': 75},
                              ];

                              return Stack(
                                children: List.generate(
                                    overlayImages!.length, (index) {
                                  if (index >= configs.length)
                                    return const SizedBox();

                                  final path =
                                      overlayImages![index];
                                  if (path.isEmpty)
                                    return const SizedBox();

                                  final config = configs[index];
                                  double size =
                                      config['size']! * scale;
                                  double left =
                                      config['x']! * scale;
                                  double top =
                                      config['y']! * scale;

                                  return Positioned(
                                    left: left,
                                    top: top,
                                    width: size,
                                    height: size,
                                    child: ClipRect(
                                      child: Image.file(
                                        File(path),
                                        fit: BoxFit.cover,
                                        width: size,
                                        height: size,
                                      ),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // 2. Frame from API – flush below poster, no gap
                if (frameUrl != null && frameUrl!.isNotEmpty)
                  SizedBox(
                    height: frameBannerHeight,
                    width: double.infinity,
                    child: frameUrl!.startsWith('http')
                        ? Image.network(
                            frameUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          )
                        : Image.file(
                            File(frameUrl!),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isNeedEdit)
                SizedBox(
                  height: buttonHeight,
                  child: ElevatedButton.icon(
                    onPressed: editBtnOnPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: buttonFontSize,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 14),
              SizedBox(
                height: buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: onSharePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  icon: const Icon(Icons.share, color: Colors.white),
                  label: Text(
                    AppLocalizations.of(context).share,
                    style: TextStyle(
                      fontSize: buttonFontSize,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                height: buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primaryColor,
                  ),
                  icon: const Icon(Icons.download, color: Colors.white),
                  label: Text(
                    AppLocalizations.of(context).download,
                    style: TextStyle(
                      fontSize: buttonFontSize,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}