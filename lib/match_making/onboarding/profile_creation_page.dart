import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../shared/aurum_theme.dart';
import 'models/profile_data.dart';
import 'controllers/profile_controller.dart';
import 'services/navigation_guard_service.dart';
import 'components/step1_basic_info.dart';
import 'components/step2_personal_details.dart';
import 'components/step3_biography.dart';
import 'components/step4_preferences.dart';
import 'components/step5_photos.dart';

class ProfileCreationPage extends StatefulWidget {
  const ProfileCreationPage({super.key});

  @override
  State<ProfileCreationPage> createState() => _ProfileCreationPageState();
}

class _ProfileCreationPageState extends State<ProfileCreationPage> {
  late ProfileController _controller;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _controller = ProfileController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<ProfileController>(
        builder: (context, controller, child) {
          // Handle different profile statuses
          if (controller.profileData.status == ProfileStatus.submitted) {
            return _buildSubmittedPage();
          }
          if (controller.profileData.status == ProfileStatus.verified) {
            return _buildApprovedPage();
          }
          if (controller.profileData.status == ProfileStatus.rejected) {
            return _buildRejectedPage();
          }

          return WillPopScope(
            onWillPop: () => NavigationGuardService.onWillPop(context),
            child: Scaffold(
              backgroundColor: Colors.white,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              leading: controller.currentStep > 0
                  ? IconButton(
                      icon: Icon(Icons.arrow_back, color: gold900),
                      onPressed: () => _goToPreviousStep(),
                    )
                  : IconButton(
                      icon: Icon(Icons.close, color: gold900),
                      onPressed: () => _showExitDialog(),
                    ),
              title: Text(
                'Create Your Profile',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: gold900,
                ),
              ),
              centerTitle: true,
            ),
            body: Stack(
              children: [
                // Gold gradient background
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.8),
                        radius: 1.2,
                        colors: [gold600.withOpacity(0.03), Colors.transparent],
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    // Progress Indicator
                    _buildProgressIndicator(controller),
                    // Form Content
                    Expanded(
                     child:Center (
                      child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 900, // or 800 if you prefer tighter
      ),
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(), // Disable swipe
                        children: [
                          Step1BasicInfo(
                            controller: controller,
                            onNext: _goToNextStep,
                            onPrevious: controller.currentStep > 0 ? _goToPreviousStep : null,
                          ),
                          Step2PersonalDetails(
                            controller: controller,
                            onNext: _goToNextStep,
                            onPrevious: _goToPreviousStep,
                          ),
                          Step3Biography(
                            controller: controller,
                            onNext: _goToNextStep,
                            onPrevious: _goToPreviousStep,
                          ),
                          Step4Preferences(
                            controller: controller,
                            onNext: _goToNextStep,
                            onPrevious: _goToPreviousStep,
                          ),
                          Step5Photos(
                            controller: controller,
                            onNext: _goToReview,
                            onPrevious: _goToPreviousStep,
                          ),
                        ],
                      ),))
                    ),
                  ],
                ),
                // Loading overlay
                if (controller.isLoading || controller.isSubmitting)
                  _buildLoadingOverlay(controller),
              ],
            ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressIndicator(ProfileController controller) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Step indicators
          Row(
            children: List.generate(controller.totalSteps, (index) {
              final isActive = index <= controller.currentStep;
              final isCompleted = index < controller.currentStep;
              
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < controller.totalSteps - 1 ? 8 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive ? gold600 : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: isCompleted
                      ? Container(
                          decoration: BoxDecoration(
                            color: gold600,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        )
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          // Step info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step ${controller.currentStep + 1} of ${controller.totalSteps}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: gold900,
                ),
              ),
              Text(
                '${(controller.profileData.completionPercentage).toInt()}% Complete',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }



  // Navigation methods
  void _goToNextStep() async {
    final success = await _controller.goToNextStep();
    if (success) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousStep() {
    _controller.goToPreviousStep();
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToReview() {
    Navigator.pushReplacementNamed(context, '/review');
  }



  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Exit Profile Creation?',
          style: GoogleFonts.cormorantGaramond(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Your progress will be saved. You can continue later.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay(ProfileController controller) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: gold600),
              const SizedBox(height: 16),
              Text(
                controller.isSubmitting ? 'Submitting Profile...' : 'Loading...',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Status pages
  Widget _buildSubmittedPage() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: gold600.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.hourglass_empty, size: 64, color: gold600),
              ),
              const SizedBox(height: 32),
              Text(
                'Profile Submitted!',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: gold900,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Thank you for creating your profile. Our team will review your information and verify your account within 24-48 hours.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => _controller.approveProfile(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold600,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(
                  'Simulate Approval (Demo)',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApprovedPage() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified, size: 64, color: Colors.green),
              ),
              const SizedBox(height: 32),
              Text(
                'Profile Approved!',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: gold900,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Congratulations! Your profile has been verified. You can now access the platform and start your journey to find your perfect match.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold600,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(
                  'Enter Aurum',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRejectedPage() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.cancel, size: 64, color: Colors.red),
              ),
              const SizedBox(height: 32),
              Text(
                'Profile Needs Review',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: gold900,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _controller.profileData.rejectionReason ?? 
                'We need some additional information to complete your profile verification. Please update your profile and resubmit.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => _controller.resetForResubmission(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold600,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(
                  'Update Profile',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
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