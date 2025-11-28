import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurum - Add Your Photos',
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      themeMode: ThemeMode.system,
      home: const AddPhotosScreen(),
    );
  }
}

class AddPhotosScreen extends StatefulWidget {
  const AddPhotosScreen({super.key});

  @override
  State<AddPhotosScreen> createState() => _AddPhotosScreenState();
}

class _AddPhotosScreenState extends State<AddPhotosScreen> {
  final List<XFile> _photos = [];
  int? _mainPhotoIndex;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickFromDevice() async {
    if (kIsWeb) {
      // Web: Use file_picker
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
      );
      if (result != null) {
        setState(() {
          for (var file in result.files) {
            _photos.add(XFile(file.path!));
          }
          if (_mainPhotoIndex == null && _photos.isNotEmpty) {
            _mainPhotoIndex = 0;
          }
        });
      }
    } else {
      // Mobile: Use image_picker
      final List<XFile>? images = await _picker.pickMultiImage();
      if (images != null && images.isNotEmpty) {
        setState(() {
          _photos.addAll(images);
          if (_mainPhotoIndex == null) _mainPhotoIndex = 0;
        });
      }
    }
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
      if (_mainPhotoIndex != null) {
        if (_photos.isEmpty) {
          _mainPhotoIndex = null;
        } else if (_mainPhotoIndex! == index) {
          _mainPhotoIndex = 0;
        } else if (_mainPhotoIndex! > index) {
          _mainPhotoIndex = _mainPhotoIndex! - 1;
        }
      }
    });
  }

  void _setMainPhoto(int index) {
    setState(() {
      _mainPhotoIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const primary = Color(0xFFD4AF37);
    const backgroundLight = Color(0xFFFFFFFF);
    const backgroundDark = Color(0xFF1A1A1A);
    const textLight = Color(0xFF222222);
    const textDark = Color(0xFFFFFFFF);
    const subtleLight = Color(0xFFCCCCCC);
    const subtleDark = Color(0xFF555555);

    return Scaffold(
      backgroundColor: isDark ? backgroundDark : backgroundLight,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Column(
                children: [
                  // Heading
                  Text(
                    "Showcase Your Best Self",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cormorant Garamond',
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isDark ? textDark : textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Upload at least one clear photo of yourself. Tap any photo to set it as your main profile picture.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                      color: (isDark ? textDark : textLight).withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(height: 2, width: 60, color: primary),
                  const SizedBox(height: 32),

                  // Upload zone
                  GestureDetector(
                    onTap: _pickFromDevice,
                    child: DottedBorderContainer(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_photo_alternate,
                            size: 50,
                            color: isDark ? subtleDark : subtleLight,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Drag & Drop Photos Here / Click to Upload",
                            style: TextStyle(
                              fontFamily: 'Cormorant Garamond',
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: isDark ? textDark : textLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Supports: JPG, PNG. Max size: 10MB",
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 14,
                              color: isDark ? subtleDark : subtleLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Photos grid
                  if (_photos.isNotEmpty)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: _photos.length,
                      itemBuilder: (context, index) {
                        final isMainPhoto = _mainPhotoIndex == index;
                        return Stack(
                          children: [
                            GestureDetector(
                              onTap: () => _setMainPhoto(index),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isMainPhoto ? primary : Colors.transparent,
                                    width: isMainPhoto ? 3 : 0,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: kIsWeb
                                      ? Image.network(
                                          _photos[index].path,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: isDark
                                                  ? subtleDark.withOpacity(0.3)
                                                  : subtleLight.withOpacity(0.3),
                                              alignment: Alignment.center,
                                              child: Icon(
                                                Icons.broken_image,
                                                color: isDark ? subtleLight : subtleDark,
                                                size: 40,
                                              ),
                                            );
                                          },
                                        )
                                      : Image.file(
                                          File(_photos[index].path),
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.white),
                                onPressed: () => _removePhoto(index),
                              ),
                            ),
                            if (isMainPhoto)
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    "MAIN",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  const SizedBox(height: 32),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: isDark ? subtleDark : subtleLight),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                          ),
                          onPressed: () {},
                          child: const Text("Back"),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                          ),
                          onPressed: _photos.isNotEmpty ? () {} : null,
                          child: const Text("Next"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DottedBorderContainer extends StatelessWidget {
  final Widget child;
  const DottedBorderContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const subtleLight = Color(0xFFCCCCCC);
    const subtleDark = Color(0xFF555555);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(
          color: isDark ? subtleDark : subtleLight,
          width: 2,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
