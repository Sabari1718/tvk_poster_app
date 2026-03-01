import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tvk_poster/presentation/common_widgets/red_yellow_text.dart';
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
    final double _designHeight = 1024;
    final double scale = (screenWidth - 36) / 1024;
    double buttonHeight = isTablet ? 60 : 50;
    double buttonFontSize = isTablet ? 18 : 16;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: RepaintBoundary(
            key: globalKey,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Builder(
                      builder: (context) {
                        if (editedImageBytes != null) {
                          return Image.memory(
                            editedImageBytes!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            gaplessPlayback: true,
                          );
                        }

                        if (isFilePost && fileImage != null) {
                          return Image.file(
                            fileImage!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                          );
                        }

                        if (imageUrl != null && imageUrl!.isNotEmpty) {
                          return CachedNetworkImage(
                            imageUrl: imageUrl!,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              alignment: Alignment.center,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.error,
                                color: Colors.red,
                              ),
                            ),
                          );
                        }

                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, size: 80),
                        );
                      },
                    ),

                    if (frameUrl != null && frameUrl!.isNotEmpty)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: frameUrl!.startsWith('http')
                            ? Image.network(
                          frameUrl!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                            : Image.file(
                          File(frameUrl!),
                          width: double.infinity,
                          fit: BoxFit.cover,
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
                                  child: Image.file(
                                    File(path),
                                    fit: BoxFit.contain,
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (isNeedEdit)
              SizedBox(
                height: buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: editBtnOnPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                  icon:
                  const Icon(Icons.edit, color: Colors.white),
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
                icon:
                const Icon(Icons.share, color: Colors.white),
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
                  backgroundColor:
                  AppColorConstants.primaryColor,
                ),
                icon: const Icon(Icons.download,
                    color: Colors.white),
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
      ],
    );
  }
}