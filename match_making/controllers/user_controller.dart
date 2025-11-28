import 'package:flutter/foundation.dart';
import '../core/secure_api_client.dart';

/*
FastAPI Backend Endpoints:

GET /users/profile
- Returns: {user profile data}

PUT /users/profile
- Body: {profile updates}
- Returns: {updated profile}

POST /users/photos/upload
- Multipart: file
- Returns: {photo_url, photo_id}

DELETE /users/photos/{photo_id}
- Returns: {success}

PUT /users/preferences
- Body: {preferences}
- Returns: {updated preferences}

GET /users/{user_id}/profile
- Returns: {public profile}

POST /users/{user_id}/block
- Returns: {success}

POST /users/{user_id}/report
- Body: {reason, description}
- Returns: {success}

GET /users/blocked
- Returns: {blocked_users: []}

Python Implementation:
- Image optimization (Pillow)
- S3/MinIO for photo storage
- CDN for photo delivery
- Privacy controls
- Cost optimization: Compress images, lazy load
*/

class UserController extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();
  
  UserProfile? _profile;
  UserPreferences? _preferences;
  List<String> _blockedUsers = [];
  bool _isLoading = false;

  UserProfile? get profile => _profile;
  UserPreferences? get preferences => _preferences;
  List<String> get blockedUsers => _blockedUsers;
  bool get isLoading => _isLoading;

  // Fetch user profile
  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();

    final response = await _api.get('/users/profile');
    
    _isLoading = false;

    if (response.success) {
      _profile = UserProfile.fromJson(response.data);
      notifyListeners();
    }
  }

  // Update profile
  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    final response = await _api.put('/users/profile', body: updates);
    
    if (response.success) {
      _profile = UserProfile.fromJson(response.data);
      notifyListeners();
      return true;
    }
    return false;
  }

  // Upload photo
  Future<String?> uploadPhoto(String filePath) async {
    final response = await _api.uploadFile('/users/photos/upload', filePath);
    
    if (response.success) {
      return response.data['photo_url'];
    }
    return null;
  }

  // Delete photo
  Future<bool> deletePhoto(String photoId) async {
    final response = await _api.delete('/users/photos/$photoId');
    return response.success;
  }

  // Fetch preferences
  Future<void> fetchPreferences() async {
    final response = await _api.get('/users/preferences');
    
    if (response.success) {
      _preferences = UserPreferences.fromJson(response.data);
      notifyListeners();
    }
  }

  // Update preferences
  Future<bool> updatePreferences(Map<String, dynamic> updates) async {
    final response = await _api.put('/users/preferences', body: updates);
    
    if (response.success) {
      _preferences = UserPreferences.fromJson(response.data);
      notifyListeners();
      return true;
    }
    return false;
  }

  // Get public profile
  Future<UserProfile?> getPublicProfile(String userId) async {
    final response = await _api.get('/users/$userId/profile');
    
    if (response.success) {
      return UserProfile.fromJson(response.data);
    }
    return null;
  }

  // Block user
  Future<bool> blockUser(String userId) async {
    final response = await _api.post('/users/$userId/block');
    
    if (response.success) {
      _blockedUsers.add(userId);
      notifyListeners();
      return true;
    }
    return false;
  }

  // Report user
  Future<bool> reportUser(String userId, String reason, String description) async {
    final response = await _api.post('/users/$userId/report', body: {
      'reason': reason,
      'description': description,
    });
    return response.success;
  }

  // Fetch blocked users
  Future<void> fetchBlockedUsers() async {
    final response = await _api.get('/users/blocked');
    
    if (response.success) {
      _blockedUsers = List<String>.from(response.data['blocked_users']);
      notifyListeners();
    }
  }
}

// Models
class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final int? age;
  final String? gender;
  final String? location;
  final String? education;
  final String? occupation;
  final String? bio;
  final List<String> photos;
  final List<String> interests;
  final bool verified;
  final bool premium;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.age,
    this.gender,
    this.location,
    this.education,
    this.occupation,
    this.bio,
    required this.photos,
    required this.interests,
    required this.verified,
    required this.premium,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      age: json['age'],
      gender: json['gender'],
      location: json['location'],
      education: json['education'],
      occupation: json['occupation'],
      bio: json['bio'],
      photos: List<String>.from(json['photos'] ?? []),
      interests: List<String>.from(json['interests'] ?? []),
      verified: json['verified'] ?? false,
      premium: json['premium'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class UserPreferences {
  final int? minAge;
  final int? maxAge;
  final String? preferredGender;
  final int? maxDistance;
  final List<String>? preferredEducation;
  final List<String>? preferredInterests;

  UserPreferences({
    this.minAge,
    this.maxAge,
    this.preferredGender,
    this.maxDistance,
    this.preferredEducation,
    this.preferredInterests,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      minAge: json['min_age'],
      maxAge: json['max_age'],
      preferredGender: json['preferred_gender'],
      maxDistance: json['max_distance'],
      preferredEducation: json['preferred_education'] != null
          ? List<String>.from(json['preferred_education'])
          : null,
      preferredInterests: json['preferred_interests'] != null
          ? List<String>.from(json['preferred_interests'])
          : null,
    );
  }
}
