import 'package:flutter/material.dart';
import 'dart:ui' as ui;

import 'package:tvk_poster/core/service/poster_generator_service.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/poster_section.dart';

class FramePreviewScreen extends StatefulWidget {
  final String name;
  final String phone;
  final String profilePicUrl;
  final String frameUrl;

  const FramePreviewScreen({
    Key? key,
    required this.name,
    required this.phone,
    required this.profilePicUrl,
    required this.frameUrl,
  }) : super(key: key);

  @override
  State<FramePreviewScreen> createState() => _FramePreviewScreenState();
}

class _FramePreviewScreenState extends State<FramePreviewScreen> {
  ui.Image? generatedImage;
  bool isGenerating = false;

  @override
  void initState() {
    super.initState();
    print('hi');
    generateAndShow();
  }

  Future<void> generateAndShow() async {
    setState(() {
      isGenerating = true;
    });
    print('hi2');
    try {
      // Reuse your existing function but return the bytes
      final bytes = await FrameGeneratorService.generateAndReturnBytes(
        name: widget.name,
        phone: widget.phone,
        profilePic: widget.profilePicUrl,
        frameUrl: widget.frameUrl,
      );

      if (bytes != null) {
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        setState(() {
          generatedImage = frame.image;
        });
        print('hi3 ${frame.image}');
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() {
        isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Your Frame Preview"),
        backgroundColor: Colors.red.shade900,
      ),
      body: Center(
        child: isGenerating
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 20),
                  Text(
                    "Generating your frame...",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              )
            : generatedImage == null
            ? Text("Failed to generate", style: TextStyle(color: Colors.red))
            : PosterSectionn(
                isTablet: false,
                frameUrl: generatedImage,
                imageUrl:
                    'https://tnposter.com/quotes/tn-poster-good-things.png',
              ),
      ),
      floatingActionButton: generatedImage != null
          ? FloatingActionButton(
              backgroundColor: Colors.red.shade900,
              child: Icon(Icons.refresh),
              onPressed: () async {
                // Save to gallery when user taps
                setState(() {
                  isGenerating = true;
                });
                final bytes =
                    await FrameGeneratorService.generateAndReturnBytes(
                      name: widget.name,
                      phone: widget.phone,
                      profilePic: widget.profilePicUrl,
                      frameUrl: widget.frameUrl,
                    );

                if (bytes != null) {
                  final codec = await ui.instantiateImageCodec(bytes);
                  final frame = await codec.getNextFrame();
                  setState(() {
                    generatedImage = frame.image;
                    isGenerating = false;
                  });
                }
              },
            )
          : null,
    );
  }
}
