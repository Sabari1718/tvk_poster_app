import 'dart:io';
import 'dart:typed_data';


import 'dart:ui' show ImageByteFormat;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';

import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';
import 'package:tvk_poster/presentation/blocs/home_bloc/home_bloc.dart';
import 'package:tvk_poster/presentation/blocs/my_account_bloc/my_account_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/common_button.dart';
import 'package:tvk_poster/presentation/common_widgets/common_text_feild.dart';
import 'package:path_provider/path_provider.dart'; // Added import
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:tvk_poster/core/utils/image_utils.dart';




class FrameEditScreen extends StatefulWidget {
  final String frameUrl;
  final String? samplePoster;
  final ProfileInfo userFrameImage;

  const FrameEditScreen({
    super.key,
    required this.frameUrl,
    this.samplePoster,
    required this.userFrameImage,
  });

  @override
  State<FrameEditScreen> createState() => _FrameEditScreenState();
}

class _FrameEditScreenState extends State<FrameEditScreen> {
  late final TextEditingController nameController = TextEditingController(
    text: widget.userFrameImage.name,
  );
  late final TextEditingController phoneController = TextEditingController(
    text: widget.userFrameImage.mobile,
  );
  late final TextEditingController addressController = TextEditingController(
    text: widget.userFrameImage.address,
  );
  late final MyAccountBloc _myAccountBloc;
  late final ValueNotifier<String> nameNotifier =
  ValueNotifier(widget.userFrameImage.name);
  late final ValueNotifier<String> title2Notifier =
  ValueNotifier(widget.userFrameImage.mobile);
  late final ValueNotifier<String> title3Notifier =
  ValueNotifier(widget.userFrameImage.address);

  final ValueNotifier<File?> profileImageNotifier = ValueNotifier(null);

  bool _isSaving = false;

  // New state variables for overlay images
  List<File?> _overlayImages = [null, null, null];
  bool _isLoadingOverlay = false;
  double? _scaleAtScaleStart;
  String? _scalingItemId;

  // Height reserved for the bottom frame banner (in logical pixels)
  static const double _frameBannerHeight = 96.0;

  @override
  void initState() {
    super.initState();
    _myAccountBloc = context.read<MyAccountBloc>();
    _loadOverlayImages();
    _loadSavedProfileImage();
    _loadSavedFrameData();// 👈 inga add pannu
  }

  Future<void> _loadSavedFrameData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedName = prefs.getString('saved_name') ?? '';
    final savedPhone = prefs.getString('saved_phone') ?? '';
    final savedAddress = prefs.getString('saved_address') ?? '';

    if (savedName.isNotEmpty) {
      nameController.text = savedName;
      nameNotifier.value = savedName;
    }

    if (savedPhone.isNotEmpty) {
      phoneController.text = savedPhone;
      title2Notifier.value = savedPhone;
    }

    if (savedAddress.isNotEmpty) {
      addressController.text = savedAddress;
      title3Notifier.value = savedAddress;
    }
  }

  Future<void> _pickAndProcessOverlay(int index) async {
    try {
      final File? croppedFile = await ImageUtils.pickAndCropImage(
        context: context,
        source: ImageSource.gallery,
        lockAspectRatio: false,
      );

      if (croppedFile == null) return;

      setState(() => _isLoadingOverlay = true);

      // ✅ Directly save picked image (NO background remove API)
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/overlay_$index.png');

      final bytes = await croppedFile.readAsBytes();
      await file.writeAsBytes(bytes);

      if (mounted) {
        setState(() {
          _overlayImages[index] = file;
        });
      }

    } catch (e) {
      print("Overlay processing error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingOverlay = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose(); // Dispose new controller
    nameNotifier.dispose();
    title2Notifier.dispose();
    title3Notifier.dispose();
    profileImageNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final File? croppedFile = await ImageUtils.pickAndCropImage(
      context: context,
      source: source,
      lockAspectRatio: true,
      cropStyle: CropStyle.circle,
    );

    if (croppedFile == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final savedPath = '${dir.path}/profile_image.png';
    final savedFile = File(savedPath);

    // 🔥 delete old image if exists
    if (await savedFile.exists()) {
      await savedFile.delete();
    }

    // 🔥 write new image
    await savedFile.writeAsBytes(await croppedFile.readAsBytes());

    if (mounted) {
      setState(() {
        profileImageNotifier.value = savedFile;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_profile_image', savedPath);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MyAccountBloc(),
      child: BlocListener<MyAccountBloc, MyAccountState>(
        listener: (context, state) {
          if (state is MyAccountLoading) {
            // optional: show loader here
          } else if (state is MyAccountSuccess) {
            context.read<HomeBloc>().add(PerformHomeEvent(''));

            Navigator.of(context)
              ..pop() // loader
              ..popUntil((route) => route.isFirst);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Frames saved!"),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state is MyAccountFailure) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Upload failed!"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Edit Frame"),
            backgroundColor: Colors.white,
          ),
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                /// ------------ LIVE PREVIEW ----------------
                ValueListenableBuilder(
                  valueListenable: profileImageNotifier,
                  builder: (_, profileImage, __) {
                    return Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          /// Background and Overlays
                          LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive design constants
                      const double designWidth = 1024.0;
                      const double designHeight = 1024.0;
                      const double designBannerHeight = 220.0; // Scaled height for the frame banner area

                      final double scale = constraints.maxWidth / designWidth;
                      final double posterAreaHeight = designHeight * scale;
                      final double bannerHeight = designBannerHeight * scale;
                      final double totalStackHeight = posterAreaHeight + bannerHeight;

                      // Configs matching the service
                      final List<Map<String, double>> configs = [
                        {'x': 20, 'y': 20, 'size': 150},
                        {'x': 180, 'y': 35, 'size': 120},
                        {'x': 310, 'y': 57.5, 'size': 75},
                      ];

                      return SizedBox(
                        width: constraints.maxWidth,
                        height: totalStackHeight,
                        child: Stack(
                          children: [
                            /// 1. Background Poster - Constrained to top area
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              bottom: bannerHeight,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.05),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.contain,
                                  alignment: Alignment.center,
                                  child: (widget.samplePoster != null &&
                                          widget.samplePoster!.isNotEmpty)
                                      ? CachedNetworkImage(
                                          imageUrl: widget.samplePoster!,
                                          width: designWidth,
                                          height: designHeight,
                                          fit: BoxFit.contain,
                                          placeholder: (context, url) =>
                                              const SizedBox(
                                            width: 100,
                                            height: 100,
                                            child: CircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.error),
                                        )
                                      : SvgPicture.asset(
                                          'assets/images/placeholder.svg',
                                          width: designWidth,
                                          height: designHeight,
                                          fit: BoxFit.contain,
                                        ),
                                ),
                              ),
                            ),

                            // Overlays (positioned relative to poster area only)
                            ...List.generate(3, (index) {
                              if (index >= configs.length) return const SizedBox();
                              final file = _overlayImages[index];
                              if (file == null) return const SizedBox();

                              final config = configs[index];
                              double size = config['size']! * scale;
                              double left = config['x']! * scale;
                              double top = config['y']! * scale;

                              return Positioned(
                                left: left,
                                top: top,
                                width: size,
                                height: size,
                                child: SizedBox(
                                  width: size,
                                  height: size,
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: Image.file(
                                      file,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              );
                            }),

                            /// 2. Frame Banner Layout (Last Child)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              height: bannerHeight,
                              child: Stack(
                                children: [
                                  // Frame background image
                                  Positioned.fill(
                                    child: Image.network(
                                      "https://tvkposter.in/background_frame/frame1.png",
                                      fit: BoxFit.fill,
                                    ),
                                  ),

                                  /// Profile image (center photo)
                                  Positioned(
                                    bottom: 10 * scale,
                                    left: 10 * scale,
                                    child: SizedBox(
                                      width: 200 * scale,
                                      height: 200 * scale,
                                      child: ClipOval(
                                        child: profileImageNotifier.value != null
                                            ? Image.file(
                                                profileImageNotifier.value!,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                color: Colors.grey[300],
                                                child: Icon(
                                                  Icons.person,
                                                  size: 80 * scale,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),

                                  /// Camera icon
                                  Positioned(
                                    bottom: 10 * scale,
                                    left: 150 * scale,
                                    child: GestureDetector(
                                      onTap: _showProfileCircle,
                                      child: Container(
                                        padding: EdgeInsets.all(8 * scale),
                                        decoration: BoxDecoration(
                                          color: AppColorConstants.primaryColor,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 3 * scale,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 30 * scale,
                                        ),
                                      ),
                                    ),
                                  ),

                                  /// Name text
                                  Positioned(
                                    bottom: 110 * scale,
                                    left: 240 * scale,
                                    child: SizedBox(
                                      width: 600 * scale,
                                      child: ValueListenableBuilder(
                                        valueListenable: nameNotifier,
                                        builder: (_, name, __) {
                                          return ShaderMask(
                                            shaderCallback: (Rect bounds) {
                                              return const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.red,
                                                  Colors.red,
                                                  Colors.yellow,
                                                  Colors.yellow,
                                                ],
                                                stops: [0.0, 0.50, 0.66, 1.0],
                                              ).createShader(bounds);
                                            },
                                            child: Text(
                                              name.isEmpty
                                                  ? (widget.userFrameImage.name.isEmpty
                                                      ? 'உங்கள் பெயர்'
                                                      : widget.userFrameImage.name)
                                                  : name,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 60 * scale,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                shadows: const [
                                                  Shadow(
                                                    color: Colors.black,
                                                    blurRadius: 6,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  /// Title 2
                                  Positioned(
                                    bottom: 60 * scale,
                                    left: 240 * scale,
                                    child: SizedBox(
                                      width: 600 * scale,
                                      child: ValueListenableBuilder(
                                        valueListenable: title2Notifier,
                                        builder: (_, phone, __) {
                                          return ShaderMask(
                                            shaderCallback: (Rect bounds) {
                                              return const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.red,
                                                  Colors.red,
                                                  Colors.yellow,
                                                  Colors.yellow,
                                                ],
                                                stops: [0.0, 0.50, 0.66, 1.0],
                                              ).createShader(bounds);
                                            },
                                            child: Text(
                                              phone.isEmpty
                                                  ? (widget.userFrameImage.mobile
                                                          .isEmpty
                                                      ? 'உங்கள் பொறுப்பு'
                                                      : widget.userFrameImage.mobile)
                                                  : phone,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 40 * scale,
                                                color: Colors.white,
                                                shadows: const [
                                                  Shadow(
                                                    color: Colors.black54,
                                                    blurRadius: 6,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  /// Title 3
                                  Positioned(
                                    bottom: 15 * scale,
                                    left: 240 * scale,
                                    child: SizedBox(
                                      width: 600 * scale,
                                      child: ValueListenableBuilder(
                                        valueListenable: title3Notifier,
                                        builder: (_, phone, __) {
                                          return ShaderMask(
                                            shaderCallback: (Rect bounds) {
                                              return const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.red,
                                                  Colors.red,
                                                  Colors.yellow,
                                                  Colors.yellow,
                                                ],
                                                stops: [0.0, 0.50, 0.66, 1.0],
                                              ).createShader(bounds);
                                            },
                                            child: Text(
                                              phone.isEmpty
                                                  ? (widget.userFrameImage.address
                                                          .isEmpty
                                                      ? 'உங்கள் சட்டமன்றம்'
                                                      : widget.userFrameImage.address)
                                                  : phone,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 40 * scale,
                                                color: Colors.white,
                                                shadows: const [
                                                  Shadow(
                                                    color: Colors.black54,
                                                    blurRadius: 6,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                const SizedBox(height: 20),

                /// ------- OVERLAY IMAGES SELECTION -------
                const Text(
                  "Select Images (Max 3)",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(3, (index) {
                      final file = _overlayImages[index];
                      return GestureDetector(
                        onTap: _isLoadingOverlay
                            ? null
                            : () => _pickAndProcessOverlay(index),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey.shade100,
                          ),
                          child: file != null
                              ? Stack(
                            children: [
                              Positioned.fill(
                                child: SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: Image.file(
                                      file,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    // Clear image
                                    setState(() {
                                      _overlayImages[index] = null;
                                    });
                                    file.delete(); // Delete local file
                                  },
                                  child: Container(
                                    color: Colors.red.withOpacity(0.7),
                                    child: const Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                              : Center(
                            child: _isLoadingOverlay
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Icon(
                              Icons.add_photo_alternate,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 20),

                /// ------- TEXT FIELDS -------
                CustomTextField(
                  controller: nameController,
                  labelText: 'உங்கள்  பெயர்',
                  onChanged: (v) => nameNotifier.value = v,
                ),
                const SizedBox(height: 10),

                CustomTextField(
                  controller: phoneController,
                  labelText: 'உங்கள் பொறுப்பு',
                  onChanged: (v) => title2Notifier.value = v,
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: addressController, // Use addressController
                  labelText: 'உங்கள் சட்டமன்றம்',
                  onChanged: (v) => title3Notifier.value = v,
                ),

                const SizedBox(height: 20),

                CommonButton(
                  title: 'Save',
                  onTap: _isSaving ? () {} : _saveFrame, // disable when saving
                  bgColor: AppColorConstants.primaryColor,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveFrame() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final name = nameController.text.trim();
      final phone = phoneController.text.trim();
      final address = addressController.text.trim();

      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Name cannot be empty")),
        );
        setState(() => _isSaving = false);
        return;
      }

      Uint8List? profilePicBytes;

      final prefs = await SharedPreferences.getInstance();
      final savedPath = prefs.getString('saved_profile_image');

      if (savedPath != null) {
        final file = File(savedPath);
        if (await file.exists()) {
          profilePicBytes = await file.readAsBytes();
        }
      }

      _myAccountBloc.add(
        PerformMyAccountEvent(
          isFrameGenerate: true,
          name: name,
          title2: phone,
          title3: address,
          profilePicBytes: profilePicBytes,
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

// ✅ SAVE PERMANENTLY
      await prefs.setString('saved_name', name);
      await prefs.setString('saved_phone', phone);
      await prefs.setString('saved_address', address);

      _myAccountBloc.add(
        PerformMyAccountEvent(
          isFrameGenerate: true,
          name: name,
          title2: phone,
          title3: address,
          profilePicBytes: profilePicBytes,
        ),
      );

// ✅ SAVE PERMANENTLY
      await prefs.setString('saved_name', name);
      await prefs.setString('saved_phone', phone);
      await prefs.setString('saved_address', address);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Frame Saved Successfully"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showProfileCircle() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text("Take Photo"),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text("Pick From Gallery"),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          if (profileImageNotifier.value != null)
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Remove Photo"),
              onTap: () {
                Navigator.pop(context);
                profileImageNotifier.value = null;
              },
            ),
        ],
      ),
    );
  }

  Future<void> _loadSavedProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('saved_profile_image');

    if (savedPath != null) {
      final file = File(savedPath);
      if (await file.exists()) {
        if (mounted) {
          profileImageNotifier.value = file;
        }
      }
    }
  }

  Future<void> _loadOverlayImages() async {
    final dir = await getApplicationDocumentsDirectory();
    final List<File?> loaded = [];
    for (int i = 0; i < 3; i++) {
      final file = File('${dir.path}/overlay_$i.png');
      loaded.add(await file.exists() ? file : null);
    }
    if (mounted) {
      setState(() {
        _overlayImages = loaded;
      });
    }
  }
}