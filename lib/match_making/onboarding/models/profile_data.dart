import 'package:flutter/foundation.dart';

enum ProfileStatus { 
  incomplete, 
  inProgress, 
  submitted, 
  pendingVerification, 
  verified, 
  rejected 
}

enum UserType { free, premium }

class ProfileData extends ChangeNotifier {
  // Basic Information (Step 1)
  String fullName = '';
  int? age;
  String? gender;
  String location = '';
  String? email;
  String? phoneNumber;
  String? phoneCountryCode = '+91';
  String? whatsAppPhoneNumber;
  String? whatsAppPhoneCountryCode = '+91';

  // Personal Details (Step 2)
  String? height;
  String? occupation;
  String? education;
  String? religion;
  String? caste;
  String? maritalStatus;

  // Biography (Step 3)
  String biography = '';
  List<String> interests = [];
  String? lookingFor;

  // Preferences (Step 4)
  int? minAge;
  int? maxAge;
  String? preferredLocation;
  String? preferredReligion;
  String? preferredEducation;

  // Photos (Step 5)
  List<String> photoUrls = [];
  String? profilePhotoUrl;

  // Status and Metadata
  ProfileStatus status = ProfileStatus.incomplete;
  UserType userType = UserType.free;
  DateTime? createdAt;
  DateTime? updatedAt;
  DateTime? submittedAt;
  DateTime? verifiedAt;
  String? rejectionReason;
  double completionPercentage = 0.0;

  ProfileData() {
    createdAt = DateTime.now();
    _calculateCompletion();
  }

  // Update methods with automatic completion calculation
  void updateBasicInfo({
    String? fullName,
    int? age,
    String? gender,
    String? location,
    String? email,
    String? phoneNumber,
    String? phoneCountryCode,
    String? whatsAppPhoneNumber,
    String? whatsAppPhoneCountryCode,
  }) {
    if (fullName != null) this.fullName = fullName;
    if (age != null) this.age = age;
    if (gender != null) this.gender = gender;
    if (location != null) this.location = location;
    if (email != null) this.email = email;
    if (phoneNumber != null) this.phoneNumber = phoneNumber;
    if (phoneCountryCode != null) this.phoneCountryCode = phoneCountryCode;
    if (whatsAppPhoneNumber != null) this.whatsAppPhoneNumber = whatsAppPhoneNumber;
    if (whatsAppPhoneCountryCode != null) this.whatsAppPhoneCountryCode = whatsAppPhoneCountryCode;
    
    _updateTimestamp();
    _calculateCompletion();
    notifyListeners();
  }

  void updatePersonalDetails({
    String? height,
    String? occupation,
    String? education,
    String? religion,
    String? caste,
    String? maritalStatus,
  }) {
    if (height != null) this.height = height;
    if (occupation != null) this.occupation = occupation;
    if (education != null) this.education = education;
    if (religion != null) this.religion = religion;
    if (caste != null) this.caste = caste;
    if (maritalStatus != null) this.maritalStatus = maritalStatus;
    
    _updateTimestamp();
    _calculateCompletion();
    notifyListeners();
  }

  void updateBiography({
    String? biography,
    List<String>? interests,
    String? lookingFor,
  }) {
    if (biography != null) this.biography = biography;
    if (interests != null) this.interests = interests;
    if (lookingFor != null) this.lookingFor = lookingFor;
    
    _updateTimestamp();
    _calculateCompletion();
    notifyListeners();
  }

  void updatePreferences({
    int? minAge,
    int? maxAge,
    String? preferredLocation,
    String? preferredReligion,
    String? preferredEducation,
  }) {
    if (minAge != null) this.minAge = minAge;
    if (maxAge != null) this.maxAge = maxAge;
    if (preferredLocation != null) this.preferredLocation = preferredLocation;
    if (preferredReligion != null) this.preferredReligion = preferredReligion;
    if (preferredEducation != null) this.preferredEducation = preferredEducation;
    
    _updateTimestamp();
    _calculateCompletion();
    notifyListeners();
  }

  void updatePhotos({
    List<String>? photoUrls,
    String? profilePhotoUrl,
  }) {
    if (photoUrls != null) this.photoUrls = photoUrls;
    if (profilePhotoUrl != null) this.profilePhotoUrl = profilePhotoUrl;
    
    _updateTimestamp();
    _calculateCompletion();
    notifyListeners();
  }

  void updateStatus(ProfileStatus newStatus, {String? rejectionReason}) {
    status = newStatus;
    if (rejectionReason != null) this.rejectionReason = rejectionReason;
    
    if (newStatus == ProfileStatus.submitted) {
      submittedAt = DateTime.now();
    } else if (newStatus == ProfileStatus.verified) {
      verifiedAt = DateTime.now();
    }
    
    _updateTimestamp();
    notifyListeners();
  }

  void _updateTimestamp() {
    updatedAt = DateTime.now();
  }

  void _calculateCompletion() {
    int completedFields = 0;
    int totalFields = 20;

    // Basic Info (8 fields)
    if (fullName.isNotEmpty) completedFields++;
    if (age != null) completedFields++;
    if (gender != null) completedFields++;
    if (location.isNotEmpty) completedFields++;
    if (email != null && email!.isNotEmpty) completedFields++;
    if (phoneNumber != null && phoneNumber!.isNotEmpty) completedFields++;
    if (phoneCountryCode != null) completedFields++;
    if (whatsAppPhoneNumber != null && whatsAppPhoneNumber!.isNotEmpty) completedFields++;

    // Personal Details (6 fields)
    if (height != null && height!.isNotEmpty) completedFields++;
    if (occupation != null && occupation!.isNotEmpty) completedFields++;
    if (education != null && education!.isNotEmpty) completedFields++;
    if (religion != null) completedFields++;
    if (maritalStatus != null) completedFields++;
    if (caste != null && caste!.isNotEmpty) completedFields++;

    // Biography (3 fields)
    if (biography.isNotEmpty) completedFields++;
    if (interests.isNotEmpty) completedFields++;
    if (lookingFor != null && lookingFor!.isNotEmpty) completedFields++;

    // Preferences (2 fields)
    if (minAge != null && maxAge != null) completedFields++;
    if (preferredLocation != null && preferredLocation!.isNotEmpty) completedFields++;

    // Photos (1 field)
    if (profilePhotoUrl != null && profilePhotoUrl!.isNotEmpty) completedFields++;

    completionPercentage = (completedFields / totalFields) * 100;
  }

  // Validation methods
  bool isStep1Valid() {
    return fullName.isNotEmpty && 
           age != null && 
           gender != null && 
           location.isNotEmpty && 
           phoneNumber != null && 
           phoneNumber!.isNotEmpty &&
           phoneCountryCode != null;
  }

  bool isStep2Valid() {
    return occupation != null && 
           occupation!.isNotEmpty &&
           education != null && 
           education!.isNotEmpty &&
           religion != null &&
           maritalStatus != null;
  }

  bool isStep3Valid() {
    return biography.isNotEmpty && biography.length >= 50;
  }

  bool isStep4Valid() {
    return minAge != null && maxAge != null && minAge! <= maxAge!;
  }

  bool isStep5Valid() {
    return profilePhotoUrl != null && profilePhotoUrl!.isNotEmpty;
  }

  bool isProfileComplete() {
    return isStep1Valid() && 
           isStep2Valid() && 
           isStep3Valid() && 
           isStep4Valid() && 
           isStep5Valid();
  }

  // Helper getters for review step
  String get preferredAgeRange {
    if (minAge != null && maxAge != null) {
      return '$minAge - $maxAge years';
    }
    return '';
  }

  String get preferredOccupation => '';
  
  List<String> get photos => photoUrls;

  // Convert to/from JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'location': location,
      'email': email,
      'phoneNumber': phoneNumber,
      'phoneCountryCode': phoneCountryCode,
      'whatsAppPhoneNumber': whatsAppPhoneNumber,
      'whatsAppPhoneCountryCode': whatsAppPhoneCountryCode,
      'height': height,
      'occupation': occupation,
      'education': education,
      'religion': religion,
      'caste': caste,
      'maritalStatus': maritalStatus,
      'biography': biography,
      'interests': interests,
      'lookingFor': lookingFor,
      'minAge': minAge,
      'maxAge': maxAge,
      'preferredLocation': preferredLocation,
      'preferredReligion': preferredReligion,
      'preferredEducation': preferredEducation,
      'photoUrls': photoUrls,
      'profilePhotoUrl': profilePhotoUrl,
      'status': status.toString(),
      'userType': userType.toString(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'submittedAt': submittedAt?.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'completionPercentage': completionPercentage,
    };
  }

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final profile = ProfileData();
    
    profile.fullName = json['fullName'] ?? '';
    profile.age = json['age'];
    profile.gender = json['gender'];
    profile.location = json['location'] ?? '';
    profile.email = json['email'];
    profile.phoneNumber = json['phoneNumber'];
    profile.phoneCountryCode = json['phoneCountryCode'] ?? '+91';
    profile.whatsAppPhoneNumber = json['whatsAppPhoneNumber'];
    profile.whatsAppPhoneCountryCode = json['whatsAppPhoneCountryCode'] ?? '+91';
    profile.height = json['height'];
    profile.occupation = json['occupation'];
    profile.education = json['education'];
    profile.religion = json['religion'];
    profile.caste = json['caste'];
    profile.maritalStatus = json['maritalStatus'];
    profile.biography = json['biography'] ?? '';
    profile.interests = List<String>.from(json['interests'] ?? []);
    profile.lookingFor = json['lookingFor'];
    profile.minAge = json['minAge'];
    profile.maxAge = json['maxAge'];
    profile.preferredLocation = json['preferredLocation'];
    profile.preferredReligion = json['preferredReligion'];
    profile.preferredEducation = json['preferredEducation'];
    profile.photoUrls = List<String>.from(json['photoUrls'] ?? []);
    profile.profilePhotoUrl = json['profilePhotoUrl'];
    
    // Parse enums
    if (json['status'] != null) {
      profile.status = ProfileStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => ProfileStatus.incomplete,
      );
    }
    
    if (json['userType'] != null) {
      profile.userType = UserType.values.firstWhere(
        (e) => e.toString() == json['userType'],
        orElse: () => UserType.free,
      );
    }
    
    // Parse dates
    if (json['createdAt'] != null) {
      profile.createdAt = DateTime.parse(json['createdAt']);
    }
    if (json['updatedAt'] != null) {
      profile.updatedAt = DateTime.parse(json['updatedAt']);
    }
    if (json['submittedAt'] != null) {
      profile.submittedAt = DateTime.parse(json['submittedAt']);
    }
    if (json['verifiedAt'] != null) {
      profile.verifiedAt = DateTime.parse(json['verifiedAt']);
    }
    
    profile.rejectionReason = json['rejectionReason'];
    profile.completionPercentage = json['completionPercentage'] ?? 0.0;
    
    return profile;
  }
}