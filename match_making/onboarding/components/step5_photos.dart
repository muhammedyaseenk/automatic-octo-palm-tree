import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/profile_controller.dart';
import '../../shared/aurum_theme.dart';

class Step5Photos extends StatefulWidget {
  final ProfileController controller;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const Step5Photos({
    super.key,
    required this.controller,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<Step5Photos> createState() => _Step5PhotosState();
}

class _Step5PhotosState extends State<Step5Photos> {
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    final profile = widget.controller.profileData;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            widget.controller.getStepTitle(4),
            style: GoogleFonts.cormorantGaramond(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              color: gold900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.controller.getStepDescription(4),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),

          // Main Profile Photo Section
          Text(
            'Profile Photo *',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: gold900,
            ),
          ),
          const SizedBox(height: 12),
          
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(
                color: profile.profilePhotoUrl != null ? gold600 : Colors.grey[300]!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
              color: profile.profilePhotoUrl != null 
                  ? Colors.transparent 
                  : gold600.withOpacity(0.05),
            ),
            child: profile.profilePhotoUrl != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          profile.profilePhotoUrl!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildUploadPlaceholder(isMain: true);
                          },
                        ),
                      ),
                      // Edit/Remove overlay
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                                onPressed: () => _uploadPhoto(isMain: true),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                                onPressed: () => _removePhoto(profile.profilePhotoUrl!),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : InkWell(
                    onTap: () => _uploadPhoto(isMain: true),
                    child: _buildUploadPlaceholder(isMain: true),
                  ),
          ),

          const SizedBox(height: 32),

          // Additional Photos Section
          Text(
            'Additional Photos (Optional)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: gold900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add up to 5 more photos to showcase your personality',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemCount: 6, // Max 5 additional photos + 1 add button
            itemBuilder: (context, index) {
              if (index < profile.photoUrls.length) {
                // Existing photo
                return _buildPhotoTile(profile.photoUrls[index], index);
              } else if (index == profile.photoUrls.length && profile.photoUrls.length < 5) {
                // Add photo button
                return _buildAddPhotoTile();
              } else {
                // Empty placeholder
                return _buildEmptyPhotoTile();
              }
            },
          ),

          const SizedBox(height: 32),

          // Photo Guidelines
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: gold600.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: gold300.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.photo_camera, color: gold600, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Photo Guidelines',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: gold900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Use clear, high-quality photos\n'
                  '• Show your face clearly in the main photo\n'
                  '• Include photos that represent your interests\n'
                  '• Avoid group photos as your main picture\n'
                  '• Keep photos recent (within 2 years)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Profile completion status
          if (profile.profilePhotoUrl != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.green[600], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Great! Your profile is ready to submit.',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.green[700],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Error message
          if (widget.controller.errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.controller.errorMessage!,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.red[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Navigation Buttons
          Row(
            children: [
              if (widget.onPrevious != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onPrevious,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: gold600),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Previous',
                      style: GoogleFonts.plusJakartaSans(
                        color: gold700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              if (widget.onPrevious != null) const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: profile.isProfileComplete() && !_isUploading
                      ? () => _submitProfile()
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold600,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isUploading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Submit Profile',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadPlaceholder({required bool isMain}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isMain ? Icons.add_a_photo : Icons.add_photo_alternate,
          size: isMain ? 48 : 32,
          color: gold600,
        ),
        SizedBox(height: isMain ? 16 : 8),
        Text(
          isMain ? 'Upload Profile Photo' : 'Add Photo',
          style: GoogleFonts.plusJakartaSans(
            fontSize: isMain ? 18 : 14,
            fontWeight: FontWeight.w600,
            color: gold700,
          ),
        ),
        if (isMain) ...[
          const SizedBox(height: 8),
          Text(
            'Tap to add your main profile photo',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhotoTile(String photoUrl, int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: gold300),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.network(
              photoUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Icon(Icons.error, color: Colors.grey[400]),
                );
              },
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _removePhoto(photoUrl),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPhotoTile() {
    return InkWell(
      onTap: () => _uploadPhoto(isMain: false),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: gold600, size: 24),
            const SizedBox(height: 4),
            Text(
              'Add Photo',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: gold700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPhotoTile() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Icon(Icons.photo, color: Colors.grey[300], size: 24),
    );
  }

  Future<void> _uploadPhoto({required bool isMain}) async {
    setState(() {
      _isUploading = true;
    });

    try {
      /*
      PRODUCTION IMPLEMENTATION:
      1. Use image_picker package to select from camera/gallery
      2. Compress image for optimal upload
      3. Show upload progress
      4. Handle upload errors gracefully
      5. Validate image format and size
      6. Add image cropping functionality
      
      Example implementation:
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        final photoUrl = await widget.controller.uploadPhoto(image);
        if (photoUrl != null) {
          if (isMain) {
            await widget.controller.updatePhotos(profilePhotoUrl: photoUrl);
          } else {
            await widget.controller.addPhoto(image);
          }
        }
      }
      */

      // Simulate photo upload for demo
      await Future.delayed(const Duration(seconds: 1));
      
      final demoPhotoUrl = isMain 
          ? 'https://via.placeholder.com/400x400/D4AF37/FFFFFF?text=Profile+Photo'
          : 'https://via.placeholder.com/300x300/B48C4C/FFFFFF?text=Photo+${widget.controller.profileData.photoUrls.length + 1}';
      
      if (isMain) {
        await widget.controller.updatePhotos(profilePhotoUrl: demoPhotoUrl);
      } else {
        final updatedPhotos = List<String>.from(widget.controller.profileData.photoUrls);
        updatedPhotos.add(demoPhotoUrl);
        await widget.controller.updatePhotos(photoUrls: updatedPhotos);
      }
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _removePhoto(String photoUrl) async {
    await widget.controller.removePhoto(photoUrl);
  }

  Future<void> _submitProfile() async {
    setState(() {
      _isUploading = true;
    });

    try {
      final success = await widget.controller.submitProfile();
      if (success && mounted) {
        // Profile submitted successfully - the controller will handle status updates
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Profile submitted successfully!',
              style: GoogleFonts.plusJakartaSans(),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
}