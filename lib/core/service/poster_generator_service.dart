import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as dart_ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' as ui;
import 'package:tvk_poster/data/models/account_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';
import 'package:path_provider/path_provider.dart';

class FrameGeneratorService {
  static final Dio _dio = Dio();

  static Future<void> generateAndUploadBulkFrames({
    required String name,
    required String phone,
    String? address, // New address field
    Uint8List? profilePicBytes, // ← NEW: local image
    String? profilePicUrl, // ← remote URL (fallback)
    required List<BackgroundFrame> backgroundFrame,
  }) async {
    try {
      print("Starting frame generation & upload...");

      // === 1. Get profile image (local first, then remote) ===
      dart_ui.Image? profileImage;
      if (profilePicBytes != null) {
        print("Using locally picked profile image");
        profileImage = await _bytesToUiImage(profilePicBytes);
      } else if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
        print("Downloading profile picture...");
        final bytes = await _getBytes(profilePicUrl);
        if (bytes == null) throw Exception("Failed to download profile pic");
        profileImage = await _bytesToUiImage(bytes);
      } else {
        throw Exception("No profile image provided");
      }

      final List<Map<String, dynamic>> generatedFrames = [];

      // Prepare directory and clear old frames
      final directory = await getApplicationDocumentsDirectory();
      final framesDir = Directory('${directory.path}/generated_frames');
      if (await framesDir.exists()) {
        // Delete all files in the directory
        await for (var file in framesDir.list()) {
          if (file is File) {
            await file.delete();
          }
        }
      } else {
        await framesDir.create(recursive: true);
      }

      // Limit to only 5 frames
      int maxFrames = backgroundFrame.length < 5 ? backgroundFrame.length : 5;
      for (int i = 0; i < maxFrames; i++) {
        final frameUrl = backgroundFrame[i].url;
        final frameCode = backgroundFrame[i].code; // for text color

        print("Generating frame ${i + 1}/${backgroundFrame.length}");

        final frameBytes = await _getBytes(frameUrl);
        if (frameBytes == null) continue;

        final recorder = dart_ui.PictureRecorder();
        final canvas = Canvas(recorder);
        final size = const Size(1024, 250);

        // Draw frame
        final frameImg = await _bytesToUiImage(frameBytes);
        canvas.drawImageRect(
          frameImg,
          Rect.fromLTWH(
            0,
            0,
            frameImg.width.toDouble(),
            frameImg.height.toDouble(),
          ),
          Rect.fromLTWH(0, 0, size.width, size.height),
          Paint()..filterQuality = FilterQuality.high,
        );

        // Profile circle
        // Profile circle - MOVED MORE TO THE LEFT
        const double profileLeft = 20; // ← was 120, now more left-aligned
        const double profileBottom = 40;
        const double profileSize =
        195; // you can increase to 200–220 if you want it bigger

        final profileRect = Rect.fromLTWH(
          profileLeft,
          size.height - profileBottom - profileSize,
          profileSize,
          profileSize,
        );

        canvas.save();
        canvas.clipPath(Path()..addOval(profileRect));
        // Fit full image inside circle without cropping (contain)
        final double pw = profileImage.width.toDouble();
        final double ph = profileImage.height.toDouble();
        final double scaleW = pw > 0 ? profileSize / pw : 1.0;
        final double scaleH = ph > 0 ? profileSize / ph : 1.0;
        final double scale = scaleW < scaleH ? scaleW : scaleH;
        final double fitW = pw * scale;
        final double fitH = ph * scale;
        final double offsetX = profileLeft + (profileSize - fitW) / 2;
        final double offsetY =
            size.height - profileBottom - profileSize + (profileSize - fitH) / 2;
        canvas.drawImageRect(
          profileImage,
          Rect.fromLTWH(0, 0, pw, ph),
          Rect.fromLTWH(offsetX, offsetY, fitW, fitH),
          Paint()..filterQuality = FilterQuality.high,
        );
        canvas.restore();

        canvas.drawCircle(
          profileRect.center,
          profileSize / 2,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6,
        );

        // Name Text
        // 1. First layout to get size
        // Name Text
        // 1. First layout to get size is already done by namePainter.layout() later but we need it for rect
        // Actually we can do it in one pass if we define rect after layout.

        final namePainter = TextPainter(textDirection: TextDirection.ltr);
        final tempNameStyle = const TextStyle(
          fontSize: 50, // Reduced from 60
          fontWeight: FontWeight.w900,
          fontFamily: 'Poppins-SemiBold',
        );
        namePainter.text = TextSpan(text: name, style: tempNameStyle);
        namePainter.layout();

        // Calculate the drawing position
        final nameOffset = Offset(
          profileLeft + profileSize + 20,
          size.height - profileBottom - profileSize + 10, // +10 offset
        );

        // Define the bounds where the text will be drawn
        final nameRect = Rect.fromLTWH(
          nameOffset.dx,
          nameOffset.dy,
          namePainter.width,
          namePainter.height,
        );

        // Create shader using global bounds (bright red and yellow)
        final nameShader = const LinearGradient(
          colors: [Colors.red, Colors.red, Colors.yellow, Colors.yellow],
          stops: [0.0, 0.50, 0.66, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(nameRect);

        // Draw Stroke
        namePainter.text = TextSpan(
          text: name,
          style: tempNameStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..color = Colors.black,
          ),
        );
        namePainter.layout();
        namePainter.paint(canvas, nameOffset);

        // Re-assign text with shader style
        namePainter.text = TextSpan(
          text: name,
          style: tempNameStyle.copyWith(
            foreground: Paint()..shader = nameShader,
            shadows: const [
              Shadow(
                offset: Offset(0, 4),
                blurRadius: 12,
                color: Colors.black54,
              ),
            ],
          ),
        );
        namePainter.layout();
        namePainter.paint(canvas, nameOffset);

        // Phone Text
        final phonePainter = TextPainter(textDirection: TextDirection.ltr);
        final tempPhoneStyle = const TextStyle(
          fontSize: 35, // Reduced from 40
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins-Medium',
        );
        phonePainter.text = TextSpan(text: phone, style: tempPhoneStyle);
        phonePainter.layout();

        final phoneOffset = Offset(
          profileLeft + profileSize + 20,
          size.height - profileBottom - profileSize + 80, // +80 offset
        );

        final phoneRect = Rect.fromLTWH(
          phoneOffset.dx,
          phoneOffset.dy,
          phonePainter.width,
          phonePainter.height,
        );

        final phoneShader = const LinearGradient(
          colors: [Colors.red, Colors.red, Colors.yellow, Colors.yellow],
          stops: [0.0, 0.50, 0.66, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(phoneRect);

        // Draw Stroke
        phonePainter.text = TextSpan(
          text: phone,
          style: tempPhoneStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..color = Colors.black,
          ),
        );
        phonePainter.layout();
        phonePainter.paint(canvas, phoneOffset);

        phonePainter.text = TextSpan(
          text: phone,
          style: tempPhoneStyle.copyWith(
            foreground: Paint()..shader = phoneShader,
            shadows: const [
              Shadow(
                offset: Offset(0, 3),
                blurRadius: 10,
                color: Colors.black54,
              ),
            ],
          ),
        );
        phonePainter.layout();
        phonePainter.paint(canvas, phoneOffset);

        // Address Text
        if (address != null && address.isNotEmpty) {
          final addressPainter = TextPainter(textDirection: TextDirection.ltr);
          final tempAddressStyle = const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins-Medium',
          );
          addressPainter.text = TextSpan(
            text: address,
            style: tempAddressStyle,
          );
          addressPainter.layout();

          final addressOffset = Offset(
            profileLeft + profileSize + 20,
            size.height - profileBottom - profileSize + 140, // +140 offset
          );

          final addressRect = Rect.fromLTWH(
            addressOffset.dx,
            addressOffset.dy,
            addressPainter.width,
            addressPainter.height,
          );

          final addressShader = const LinearGradient(
            colors: [Colors.red, Colors.red, Colors.yellow, Colors.yellow],
            stops: [0.0, 0.50, 0.66, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(addressRect);

          // Draw Stroke
          addressPainter.text = TextSpan(
            text: address,
            style: tempAddressStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 4
                ..color = Colors.black,
            ),
          );
          addressPainter.layout();
          addressPainter.paint(canvas, addressOffset);

          addressPainter.text = TextSpan(
            text: address,
            style: tempAddressStyle.copyWith(
              foreground: Paint()..shader = addressShader,
              shadows: const [
                Shadow(
                  offset: Offset(0, 3),
                  blurRadius: 10,
                  color: Colors.black54,
                ),
              ],
            ),
          );
          addressPainter.layout();
          addressPainter.paint(canvas, addressOffset);
        }

        // Convert to PNG
        final picture = recorder.endRecording();
        final img = await picture.toImage(1024, 250);
        final pngBytes = (await img.toByteData(
          format: dart_ui.ImageByteFormat.png,
        ))!.buffer.asUint8List();

        // SAVE LOCALLY INSTEAD OF UPLOAD
        final directory = await getApplicationDocumentsDirectory();
        final framesDir = Directory('${directory.path}/generated_frames');
        if (!await framesDir.exists()) {
          await framesDir.create(recursive: true);
        }

        final file = File('${framesDir.path}/$name-frame-${i + 1}.png');
        await file.writeAsBytes(pngBytes);
        print("Saved frame locally to: ${file.path}");

        generatedFrames.add({
          "path": file.path,
          // "bytes": pngBytes, // Don't need bytes in memory if saving to file immediately, but keeping structure if needed
        });
      }

      if (generatedFrames.isEmpty) throw Exception("No frames generated");

      // Upload all at once
      await AccountRepo().uploadFramesBulk(
        // frames: generatedFrames,
        fullName: name,
        title1: name,
        title2: phone,
        title3: address ?? '',
      );

      print("All custom frames generated and saved locally!");
    } catch (e) {
      print("Bulk generation/upload failed: $e");
      rethrow;
    }
  }

  /// ---- GET IMAGE BYTES (URL or LOCAL PATH) ----
  static Future<Uint8List?> _getBytes(String pathOrUrl) async {
    try {
      if (pathOrUrl.startsWith('http')) {
        final response = await _dio.get(
          pathOrUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        return Uint8List.fromList(response.data);
      } else {
        final file = File(pathOrUrl);
        if (await file.exists()) {
          return await file.readAsBytes();
        }
      }
      return null;
    } catch (e) {
      print("Error getting bytes from $pathOrUrl: $e");
      return null;
    }
  }

  /// ---- CONVERT BYTES → ui.Image ----
  static Future<dart_ui.Image> _bytesToUiImage(Uint8List bytes) async {
    final codec = await dart_ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  // ADD THIS FUNCTION TO RETURN BYTES INSTEAD OF JUST SAVING
  static Future<Uint8List?> generateAndReturnBytes({
    required String name,
    required String phone,
    required String profilePic,
    required String frameUrl,
  }) async {
    try {
      final frameBytes = await _getBytes(frameUrl);
      final profileBytes = await _getBytes(profilePic);

      if (frameBytes == null || profileBytes == null) return null;

      final recorder = dart_ui.PictureRecorder();
      final canvas = dart_ui.Canvas(
        recorder,
      ); // Using dart_ui.Canvas explicitly here as it was ui.Canvas before which was ambiguous or from rendering? Actually Canvas is exposed by material too. Let's start with dart_ui.Canvas.
      final size = const Size(1024, 250);

      // === 1. Draw the decorative frame (full size, no black background) ===
      final frameImage = await _bytesToUiImage(frameBytes);
      canvas.drawImageRect(
        frameImage,
        Rect.fromLTWH(
          0,
          0,
          frameImage.width.toDouble(),
          frameImage.height.toDouble(),
        ),
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..filterQuality = FilterQuality.high,
      );

      // === 2. Draw circular profile picture (bottom-left, same as good image) ===
      final profileImage = await _bytesToUiImage(profileBytes);

      // Position: matches your good design
      const double profileLeft = 120;
      const double profileBottom = 40;
      const double profileSize = 180;

      final profileRect = Rect.fromLTWH(
        profileLeft,
        size.height - profileBottom - profileSize,
        profileSize,
        profileSize,
      );

      canvas.save();
      canvas.clipPath(Path()..addOval(profileRect));

      // Calculate source rectangle to center-crop & cover the circle
      final srcSize = profileImage.width < profileImage.height
          ? profileImage.width.toDouble()
          : profileImage.height.toDouble();

      final srcOffsetX = (profileImage.width - srcSize) / 2;
      final srcOffsetY = (profileImage.height - srcSize) / 2;

      final srcRect = Rect.fromLTWH(srcOffsetX, srcOffsetY, srcSize, srcSize);

      canvas.drawImageRect(
        profileImage,
        srcRect, // center-cropped source
        profileRect, // destination = full circle
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      // Optional: add a thin white border around profile (looks premium)
      canvas.drawCircle(
        profileRect.center,
        profileSize / 2,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );

      // === 3. Draw Name (big, bold, white with shadow) ===
      final nameStyle = TextStyle(
        fontSize: 60,
        fontWeight: FontWeight.w900,
        fontFamily: 'Poppins-SemiBold',
        color: Colors.white,

        shadows: const [
          Shadow(offset: Offset(0, 4), blurRadius: 12, color: Colors.black54),
        ],
      );

      final nameOffset = Offset(
        profileLeft + profileSize + 60,
        size.height - profileBottom - profileSize + 15,
      );

      final namePainter = TextPainter(textDirection: TextDirection.ltr);

      // Draw Stroke
      namePainter.text = TextSpan(
        text: name,
        style: nameStyle.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = Colors.black,
          shadows: [],
        ),
      );
      namePainter.layout();
      namePainter.paint(canvas, nameOffset);

      // Draw Fill
      namePainter.text = TextSpan(text: name, style: nameStyle);
      namePainter.layout();
      namePainter.paint(canvas, nameOffset);

      // === 4. Draw Phone Number (slightly smaller) ===
      final phoneStyle = TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.bold,
        fontFamily: 'Poppins-Medium',
        color: Colors.white,
        shadows: const [
          Shadow(offset: Offset(0, 3), blurRadius: 10, color: Colors.black54),
        ],
      );

      final phoneOffset = Offset(
        profileLeft + profileSize + 60,
        size.height - profileBottom - profileSize + 110,
      );

      final phonePainter = TextPainter(textDirection: TextDirection.ltr);

      // Draw Stroke
      phonePainter.text = TextSpan(
        text: phone,
        style: phoneStyle.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = Colors.black,
          shadows: [],
        ),
      );
      phonePainter.layout();
      phonePainter.paint(canvas, phoneOffset);

      // Draw Fill
      phonePainter.text = TextSpan(text: phone, style: phoneStyle);
      phonePainter.layout();
      phonePainter.paint(canvas, phoneOffset);

      print("✔ Frame generated perfectly → matches your good design!");

      final picture = recorder.endRecording();
      final img = await picture.toImage(1024, 250);
      final byteData = await img.toByteData(
        format: dart_ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print("Generate bytes failed: $e");
      return null;
    }
  }

  /// ---- ADD WATERMARK ----
  static Future<Uint8List?> addWatermark(Uint8List imageBytes) async {
    try {
      final image = await _bytesToUiImage(imageBytes);
      final recorder = dart_ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final size = Size(image.width.toDouble(), image.height.toDouble());

      // 1. Draw Original Image
      canvas.drawImage(image, Offset.zero, Paint());

      // 2. Configure Watermark Text
      const String watermarkText = "TVK Poster";
      final double fontSize = size.width * 0.08; // 8% of image width

      final textStyle = TextStyle(
        color: Colors.white.withOpacity(0.5),
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Poppins-Bold',
        shadows: [
          Shadow(
            blurRadius: 10.0,
            color: Colors.black.withOpacity(0.5),
            offset: const Offset(2.0, 2.0),
          ),
        ],
      );

      final textSpan = TextSpan(text: watermarkText, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      textPainter.layout();

      // 3. Draw Watermark (Diagonal & Repeated)
      canvas.save();
      // Calculate center to rotate around
      final cx = size.width / 2;
      final cy = size.height / 2;

      // Translate to center, rotate, translate back
      canvas.translate(cx, cy);
      canvas.rotate(-0.5); // Rotate -0.5 radians (approx -30 degrees)
      canvas.translate(-cx, -cy);

      // Draw centered
      final offset = Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      );
      textPainter.paint(canvas, offset);

      // Restore to draw other repeat instances if needed, or just leave as one big centered watermark
      // For better coverage, let's draw a few more

      canvas.restore();

      // 4. Convert back to bytes
      final picture = recorder.endRecording();
      final img = await picture.toImage(image.width, image.height);
      final byteData = await img.toByteData(
        format: dart_ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print("Error adding watermark: $e");
      return null;
    }
  }

  /// ---- COMPOSITE POSTER WITH FRAME ----
  static Future<Uint8List?> compositePosterWithFrame({
    required Uint8List posterBytes,
    required String frameUrl,
    List<String>? overlayImages, // New parameter
  }) async {
    try {
      print("Starting high-res compositing...");

      // 1. Load Poster Image to get its original resolution
      final posterImage = await _bytesToUiImage(posterBytes);
      final double width = posterImage.width.toDouble();
      final double height = posterImage.height.toDouble();

      print("Original Poster Size: ${width.toInt()}x${height.toInt()}");

      // 2. Load Frame
      final frameBytes = await _getBytes(frameUrl);
      if (frameBytes == null) {
        print("Failed to load frame from: $frameUrl");
        return null;
      }
      final frameImage = await _bytesToUiImage(frameBytes);

      // Calculate frame height relative to poster width (original frame is 1024x250)
      final double frameHeight = (250 / 1024) * width;

      // 3. Composite on Canvas - CLEAN composition: remove old frame first
      final recorder = dart_ui.PictureRecorder();
      final canvas = Canvas(recorder);

      // Draw ONLY the poster content area (exclude bottom frame region) - removes old frame
      final contentHeight = height - frameHeight;
      if (contentHeight > 0) {
        canvas.drawImageRect(
          posterImage,
          Rect.fromLTWH(0, 0, width, contentHeight),
          Rect.fromLTWH(0, 0, width, contentHeight),
          Paint()..filterQuality = FilterQuality.high,
        );
      }

      // --- Draw Overlay Images (Top-Left) - fit full image with BoxFit.contain ---
      if (overlayImages != null) {
        final double scaleFactor = width / 1024.0;
        final List<Map<String, double>> configs = [
          {'x': 20, 'y': 20, 'size': 150},
          {'x': 180, 'y': 35, 'size': 120},
          {'x': 310, 'y': 57.5, 'size': 75},
        ];

        for (int i = 0; i < overlayImages.length; i++) {
          if (i >= configs.length) break;
          final path = overlayImages[i];
          if (path.isEmpty) continue;

          final bytes = await _getBytes(path);
          if (bytes != null) {
            final img = await _bytesToUiImage(bytes);
            final config = configs[i];

            final double targetSize = config['size']! * scaleFactor;
            final double x = config['x']! * scaleFactor;
            final double y = config['y']! * scaleFactor;

            // Fit and resize photo perfectly - full image visible without cropping (contain)
            final double imgW = img.width.toDouble();
            final double imgH = img.height.toDouble();
            final double scaleW = imgW > 0 ? targetSize / imgW : 1.0;
            final double scaleH = imgH > 0 ? targetSize / imgH : 1.0;
            final double scale = scaleW < scaleH ? scaleW : scaleH;
            final double fitW = imgW * scale;
            final double fitH = imgH * scale;
            final double offsetX = x + (targetSize - fitW) / 2;
            final double offsetY = y + (targetSize - fitH) / 2;

            canvas.drawImageRect(
              img,
              Rect.fromLTWH(0, 0, imgW, imgH),
              Rect.fromLTWH(offsetX, offsetY, fitW, fitH),
              Paint()..filterQuality = FilterQuality.high,
            );
          }
        }
      }

      // Draw NEW frame as the ONLY visible frame - no overlapping or double effect
      canvas.drawImageRect(
        frameImage,
        Rect.fromLTWH(
          0,
          0,
          frameImage.width.toDouble(),
          frameImage.height.toDouble(),
        ),
        Rect.fromLTWH(0, height - frameHeight, width, frameHeight),
        Paint()..filterQuality = FilterQuality.high,
      );

      // 4. Finalize
      final picture = recorder.endRecording();
      final finalImg = await picture.toImage(width.toInt(), height.toInt());
      final byteData = await finalImg.toByteData(
        format: dart_ui.ImageByteFormat.png,
      );

      print("Compositing complete at original resolution!");
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print("High-res compositing failed: $e");
      return null;
    }
  }
}
