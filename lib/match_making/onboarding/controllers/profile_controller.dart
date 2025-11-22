import 'package:flutter/foundation.dart';
import '../models/profile_data.dart';
import '../services/profile_service.dart';
import '../services/navigation_guard_service.dart';
import '../services/validation_service.dart';

class ProfileController extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  
  ProfileData _profileData = ProfileData();
  int _currentStep = 0;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSubmitting = false;

  // Getters
  ProfileData get profileData => _profileData;
  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;
  int get totalSteps => 5;
  double get progress => (_currentStep + 1) / totalSteps;

  // Step validation getters
  bool get canProceedFromStep1 => _profileData.isStep1Valid();
  bool get canProceedFromStep2 => _profileData.isStep2Valid();
  bool get canProceedFromStep3 => _profileData.isStep3Valid();
  bool get canProceedFromStep4 => _profileData.isStep4Valid();
  bool get canProceedFromStep5 => _profileData.isStep5Valid();

  ProfileController() {
    _loadProfileData();
    NavigationGuardService.setController(this);
  }

  // Load existing profile data (from local storage or API)
  Future<void> _loadProfileData() async {
    _setLoading(true);
    try {
      final savedProfile = await _profileService.loadProfile();
      if (savedProfile != null) {
        _profileData = savedProfile;
        // Set current step based on completion
        _currentStep = _determineCurrentStep();
      }
    } catch (e) {
      _setError('Failed to load profile data: $e');
    } finally {
      _setLoading(false);
    }
  }

  int _determineCurrentStep() {
    if (!_profileData.isStep1Valid()) return 0;
    if (!_profileData.isStep2Valid()) return 1;
    if (!_profileData.isStep3Valid()) return 2;
    if (!_profileData.isStep4Valid()) return 3;
    if (!_profileData.isStep5Valid()) return 4;
    return 4; // All steps complete
  }

  // Navigation methods
  void goToStep(int step) {
    if (step >= 0 && step < totalSteps) {
      _currentStep = step;
      notifyListeners();
    }
  }

  bool canGoToNextStep() {
    switch (_currentStep) {
      case 0: return canProceedFromStep1;
      case 1: return canProceedFromStep2;
      case 2: return canProceedFromStep3;
      case 3: return canProceedFromStep4;
      case 4: return canProceedFromStep5;
      default: return false;
    }
  }

  Future<bool> goToNextStep() async {
    if (!canGoToNextStep()) {
      _setError(_getStepValidationError());
      return false;
    }

    _clearError();
    
    // Save current step data
    await _saveCurrentStepData();
    
    if (_currentStep < totalSteps - 1) {
      _currentStep++;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  void goToPreviousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      _clearError();
      notifyListeners();
    }
  }

  String _getStepValidationError() {
    switch (_currentStep) {
      case 0: return 'Please complete all required fields: Name, Age, Gender, Location, and Phone Number';
      case 1: return 'Please complete all required fields: Occupation, Education, Religion, and Marital Status';
      case 2: return 'Please write at least 50 characters about yourself';
      case 3: return 'Please set your age preferences';
      case 4: return 'Please upload at least one profile photo';
      default: return 'Please complete the current step';
    }
  }

  // Data update methods
  Future<void> updateBasicInfo({
    String? fullName,
    int? age,
    String? gender,
    String? location,
    String? email,
    String? phoneNumber,
    String? phoneCountryCode,
    String? whatsAppPhoneNumber,
    String? whatsAppPhoneCountryCode,
  }) async {
    // Rate limiting check
    if (!ValidationService.checkRateLimit('update_basic_info')) {
      throw Exception('Too many updates. Please wait a moment.');
    }
    
    // Sanitize inputs
    final sanitizedName = fullName != null ? ValidationService.sanitizeInput(fullName) : null;
    final sanitizedLocation = location != null ? ValidationService.sanitizeInput(location) : null;
    final sanitizedEmail = email != null ? ValidationService.sanitizeInput(email) : null;
    
    _profileData.updateBasicInfo(
      fullName: sanitizedName,
      age: age,
      gender: gender,
      location: sanitizedLocation,
      email: sanitizedEmail,
      phoneNumber: phoneNumber,
      phoneCountryCode: phoneCountryCode,
      whatsAppPhoneNumber: whatsAppPhoneNumber,
      whatsAppPhoneCountryCode: whatsAppPhoneCountryCode,
    );
    
    NavigationGuardService.markAsChanged();
    await _saveCurrentStepData();
    notifyListeners();
  }

  Future<void> updatePersonalDetails({
    String? height,
    String? occupation,
    String? education,
    String? religion,
    String? caste,
    String? maritalStatus,
  }) async {
    _profileData.updatePersonalDetails(
      height: height,
      occupation: occupation,
      education: education,
      religion: religion,
      caste: caste,
      maritalStatus: maritalStatus,
    );
    
    await _saveCurrentStepData();
    notifyListeners();
  }

  Future<void> updateBiography({
    String? biography,
    List<String>? interests,
    String? lookingFor,
  }) async {
    _profileData.updateBiography(
      biography: biography,
      interests: interests,
      lookingFor: lookingFor,
    );
    
    await _saveCurrentStepData();
    notifyListeners();
  }

  Future<void> updatePreferences({
    int? minAge,
    int? maxAge,
    String? preferredLocation,
    String? preferredReligion,
    String? preferredEducation,
  }) async {
    _profileData.updatePreferences(
      minAge: minAge,
      maxAge: maxAge,
      preferredLocation: preferredLocation,
      preferredReligion: preferredReligion,
      preferredEducation: preferredEducation,
    );
    
    await _saveCurrentStepData();
    notifyListeners();
  }

  Future<void> updatePhotos({
    List<String>? photoUrls,
    String? profilePhotoUrl,
  }) async {
    _profileData.updatePhotos(
      photoUrls: photoUrls,
      profilePhotoUrl: profilePhotoUrl,
    );
    
    await _saveCurrentStepData();
    notifyListeners();
  }

  // Photo upload methods
  Future<String?> uploadPhoto(dynamic photoFile) async {
    _setLoading(true);
    try {
      final photoUrl = await _profileService.uploadPhoto(photoFile);
      return photoUrl;
    } catch (e) {
      _setError('Failed to upload photo: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addPhoto(dynamic photoFile) async {
    final photoUrl = await uploadPhoto(photoFile);
    if (photoUrl != null) {
      final updatedPhotos = List<String>.from(_profileData.photoUrls);
      updatedPhotos.add(photoUrl);
      
      await updatePhotos(
        photoUrls: updatedPhotos,
        profilePhotoUrl: _profileData.profilePhotoUrl ?? photoUrl,
      );
    }
  }

  Future<void> removePhoto(String photoUrl) async {
    final updatedPhotos = List<String>.from(_profileData.photoUrls);
    updatedPhotos.remove(photoUrl);
    
    String? newProfilePhoto = _profileData.profilePhotoUrl;
    if (newProfilePhoto == photoUrl) {
      newProfilePhoto = updatedPhotos.isNotEmpty ? updatedPhotos.first : null;
    }
    
    await updatePhotos(
      photoUrls: updatedPhotos,
      profilePhotoUrl: newProfilePhoto,
    );
  }

  Future<void> setProfilePhoto(String photoUrl) async {
    await updatePhotos(profilePhotoUrl: photoUrl);
  }

  // Profile submission
  Future<bool> submitProfile() async {
    if (!_profileData.isProfileComplete()) {
      _setError('Please complete all required fields before submitting');
      return false;
    }

    _setSubmitting(true);
    try {
      _profileData.updateStatus(ProfileStatus.submitted);
      await _profileService.submitProfile(_profileData);
      
      // In production, this would trigger admin review process
      await _simulateAdminReview();
      
      return true;
    } catch (e) {
      _setError('Failed to submit profile: $e');
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  // Simulate admin review process (for demo)
  Future<void> _simulateAdminReview() async {
    // In production, this would be handled by backend admin panel
    await Future.delayed(const Duration(seconds: 2));
    
    // Simulate approval (90% chance)
    final isApproved = DateTime.now().millisecond % 10 != 0;
    
    if (isApproved) {
      _profileData.updateStatus(ProfileStatus.verified);
    } else {
      _profileData.updateStatus(
        ProfileStatus.rejected,
        rejectionReason: 'Profile photos need to be clearer. Please upload high-quality images.',
      );
    }
    
    await _profileService.saveProfile(_profileData);
    notifyListeners();
  }

  // Manual admin actions (for demo)
  Future<void> approveProfile() async {
    _profileData.updateStatus(ProfileStatus.verified);
    await _profileService.saveProfile(_profileData);
    notifyListeners();
  }

  Future<void> rejectProfile(String reason) async {
    _profileData.updateStatus(ProfileStatus.rejected, rejectionReason: reason);
    await _profileService.saveProfile(_profileData);
    notifyListeners();
  }

  // Reset profile for resubmission
  Future<void> resetForResubmission() async {
    _profileData.updateStatus(ProfileStatus.inProgress);
    _currentStep = _determineCurrentStep();
    await _profileService.saveProfile(_profileData);
    notifyListeners();
  }

  // Save current step data (public method for navigation guard)
  Future<void> saveCurrentStepData() async {
    try {
      await _profileService.saveProfile(_profileData);
      NavigationGuardService.markAsSaved();
    } catch (e) {
      debugPrint('Failed to save profile data: $e');
      throw e;
    }
  }

  // Private save method
  Future<void> _saveCurrentStepData() async {
    await saveCurrentStepData();
  }

  // Utility methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setSubmitting(bool submitting) {
    _isSubmitting = submitting;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Get step title
  String getStepTitle(int step) {
    switch (step) {
      case 0: return 'Basic Information';
      case 1: return 'Personal Details';
      case 2: return 'About You';
      case 3: return 'Preferences';
      case 4: return 'Photos';
      default: return 'Profile Setup';
    }
  }

  // Get step description
  String getStepDescription(int step) {
    switch (step) {
      case 0: return 'Let\'s start with your basic details';
      case 1: return 'Tell us more about yourself';
      case 2: return 'Share your story and interests';
      case 3: return 'What are you looking for?';
      case 4: return 'Add photos to complete your profile';
      default: return 'Complete your profile setup';
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}