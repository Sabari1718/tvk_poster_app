import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';

class ProductPostSection extends StatelessWidget {
  final File? userImage;
  final GlobalKey previewContainer;
  final double screenWidth;
  final bool isTablet;
  final VoidCallback tapAddPosterBtn;
  final VoidCallback downloadBtn;
  final VoidCallback editBtn;

  const ProductPostSection({
    super.key,
    this.userImage,
    required this.previewContainer,
    required this.screenWidth,
    required this.isTablet,
    required this.tapAddPosterBtn,
    required this.downloadBtn,
    required this.editBtn,
  });

  @override
  Widget build(BuildContext context) {
    double imageHeight = isTablet ? 400 : 380;
    double buttonHeight = isTablet ? 60 : 50;
    double buttonFontSize = isTablet ? 18 : 16;
    double shareButtonWidth = isTablet ? 100 : 150;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: RepaintBoundary(
            key: previewContainer,
            child: Stack(
              children: [
                Image.network(
                  'https://i.ibb.co/m5R38VwZ/18761fc1-70b2-4cac-bc1a-5bf8879efa74.png',
                  fit: BoxFit.cover,
                  height: imageHeight,
                  width: double.infinity,
                ),
                Positioned(
                  left: 85,
                  top: 70,
                  child: ClipOval(
                    child: GestureDetector(
                      onTap: tapAddPosterBtn,
                      child: Container(
                        width: 240,
                        height: 240,
                        color: Colors.grey[200],
                        child: userImage == null
                            ? Center(
                                child: Text(
                                  'Tap Add Photo',
                                  style: TextStyle(fontSize: 20),
                                ),
                              )
                            : InteractiveViewer(
                                minScale: 0.5,
                                maxScale: 3.0,
                                child: Image.file(
                                  userImage!,
                                  fit: BoxFit.cover,
                                  width: 196,
                                  height: 196,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: buttonHeight,
              width: shareButtonWidth,
              child: ElevatedButton.icon(
                onPressed: editBtn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.share, color: Colors.white),
                label: Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: buttonFontSize,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            SizedBox(
              height: buttonHeight,
              width: shareButtonWidth,
              child: ElevatedButton.icon(
                onPressed: downloadBtn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.file_download, color: Colors.white),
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
