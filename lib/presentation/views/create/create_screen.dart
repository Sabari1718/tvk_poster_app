import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/presentation/cubit/create_post_preview_cubit/create_post_preview_cubit.dart';
import 'package:tvk_poster/presentation/views/poster_download/poster_download_screen.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // No need to load assets manually anymore.
  }

  Future<void> _pickImage(BuildContext context) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        final File file = File(pickedFile.path);
        context.read<CreatePostPreviewCubit>().selectFile(file);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  Future<void> _cropImage(File? selectedFile, BuildContext context) async {
    if (selectedFile == null) return;

    try {
      CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: selectedFile.path,
        compressFormat: ImageCompressFormat.png,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Crop Image'),
        ],
      );

      if (!mounted) return;

      if (cropped == null) {
        // User cancelled cropping
        return;
      }

      final croppedFile = File(cropped.path);

      context.read<CreatePostPreviewCubit>().selectFile(croppedFile);

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PosterDownloadScreen(
            isCreatePoster: true,
            fileImage: croppedFile,
          ),
        ),
      );
    } catch (e) {
      debugPrint("Crop Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffF5F7FA), Color(0xffE4ECF7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<CreatePostPreviewCubit, CreatePostPreviewState>(
            builder: (context, state) {
              File? selectedFile;

              if (state is CreatePostPreviewSelected) {
                selectedFile = state.selectedFile;
              }

              return Column(
                children: [
                  const SizedBox(height: 20),

                  /// Title
                  const Text(
                    "Create Poster",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 30),

                  /// Image Preview Card
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onTap: () => _pickImage(context),
                        child: Container(
                          width: 320,
                          height: 420,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 20,
                                color: Colors.black.withOpacity(0.1),
                              ),
                            ],
                          ),
                          child: selectedFile == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.add_photo_alternate,
                                      size: 80,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 15),
                                    Text(
                                      "Tap to select image",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.file(
                                    selectedFile,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),

                  /// Next Button
                  if (selectedFile != null)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () => _cropImage(selectedFile, context),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 5,
                          ),
                          child: const Text(
                            "Next",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
