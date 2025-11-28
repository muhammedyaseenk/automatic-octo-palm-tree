import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../shared/aurum_theme.dart';
import '../controllers/profile_controller.dart';

class NavigationGuardService {
  static bool _hasUnsavedChanges = false;
  static ProfileController? _controller;

  static void setController(ProfileController controller) {
    _controller = controller;
  }

  static void markAsChanged() {
    _hasUnsavedChanges = true;
  }

  static void markAsSaved() {
    _hasUnsavedChanges = false;
  }

  static bool hasUnsavedChanges() {
    return _hasUnsavedChanges;
  }

  // Show confirmation dialog before navigation
  static Future<bool> showExitConfirmation(BuildContext context) async {
    if (!_hasUnsavedChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Unsaved Changes',
          style: GoogleFonts.cormorantGaramond(
            fontWeight: FontWeight.w600,
            color: gold900,
          ),
        ),
        content: Text(
          'You have unsaved changes. Your progress will be automatically saved before leaving.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Stay',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // Auto-save before leaving
              if (_controller != null) {
                try {
                  await _controller!.saveCurrentStepData();
                  markAsSaved();
                } catch (e) {
                  // Handle save error
                }
              }
              Navigator.of(context).pop(true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: gold600),
            child: Text(
              'Save & Leave',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  // Auto-save on app lifecycle changes
  static Future<void> handleAppLifecycleChange(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused || 
        state == AppLifecycleState.detached) {
      if (_hasUnsavedChanges && _controller != null) {
        try {
          await _controller!.saveCurrentStepData();
          markAsSaved();
        } catch (e) {
          // Log error but don't throw
        }
      }
    }
  }

  // Prevent browser back button data loss
  static Future<bool> onWillPop(BuildContext context) async {
    return await showExitConfirmation(context);
  }
}