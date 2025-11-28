import 'package:flutter/foundation.dart';
import '../core/secure_api_client.dart';

/*
FastAPI Backend Endpoints:

GET /matches/discover
- Query: ?page=1&limit=20&filters={...}
- Returns: {matches: [], total, has_more}

GET /matches/daily
- Returns: {matches: [], generated_at}

POST /matches/{user_id}/interest
- Body: {message}
- Returns: {success, interest_id}

POST /matches/{user_id}/like
- Returns: {success, is_mutual}

POST /matches/{user_id}/pass
- Returns: {success}

GET /matches/sent-interests
- Returns: {interests: []}

GET /matches/received-interests
- Returns: {interests: []}

POST /matches/interests/{id}/accept
- Returns: {success, chat_id}

POST /matches/interests/{id}/reject
- Returns: {success}

GET /matches/compatibility/{user_id}
- Returns: {score, factors: []}

Python Implementation:
- ML-based compatibility scoring
- Redis caching for performance
- Elasticsearch for advanced search
- Daily match generation (Celery task)
- Cost optimization: Cache results 24h
*/

class MatchController extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();
  
  List<MatchProfile> _matches = [];
  List<MatchProfile> _dailyMatches = [];
  List<Interest> _sentInterests = [];
  List<Interest> _receivedInterests = [];
  List<String> _skippedProfiles = [];
  List<String> _lovedProfiles = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;

  List<MatchProfile> get matches => _matches;
  List<MatchProfile> get dailyMatches => _dailyMatches;
  List<Interest> get sentInterests => _sentInterests;
  List<Interest> get receivedInterests => _receivedInterests;
  List<String> get skippedProfiles => _skippedProfiles;
  List<String> get lovedProfiles => _lovedProfiles;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;

  // Discover matches with filters
  Future<void> discoverMatches({
    Map<String, dynamic>? filters,
    bool loadMore = false,
  }) async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();

    if (!loadMore) {
      _currentPage = 1;
      _matches.clear();
    }

    // Mock data for testing
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockMatches = List.generate(12, (index) => MatchProfile(
      id: 'user_$index',
      name: ['Anjali Menon', 'Priya Sharma', 'Kavya Nair', 'Riya Patel'][index % 4],
      age: 25 + (index % 8),
      location: ['Mumbai', 'Delhi', 'Bangalore', 'Chennai'][index % 4],
      education: ['IIT Delhi', 'IIM Bangalore', 'BITS Pilani', 'NIT Trichy'][index % 4],
      photoUrl: 'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg',
      interests: ['Classical Music', 'Travel', 'Literature', 'Art'],
      bio: 'Creating meaningful technology by day, exploring classical arts by night.',
      verified: index % 3 == 0,
      premium: index % 2 == 0,
    ));

    _isLoading = false;
    
    if (loadMore) {
      _matches.addAll(mockMatches);
    } else {
      _matches = mockMatches;
    }
    
    _hasMore = true;
    _currentPage++;
    notifyListeners();
  }

  // Get daily matches
  Future<void> fetchDailyMatches() async {
    final response = await _api.get('/matches/daily');
    
    if (response.success) {
      final List<dynamic> data = response.data['matches'];
      _dailyMatches = data.map((e) => MatchProfile.fromJson(e)).toList();
      notifyListeners();
    }
  }

  // Send interest
  Future<bool> sendInterest(String userId, {String? message}) async {
    final response = await _api.post('/matches/$userId/interest', body: {
      if (message != null) 'message': message,
    });
    
    if (response.success) {
      await fetchSentInterests();
      return true;
    }
    return false;
  }

  // Like profile
  Future<bool> likeProfile(String userId) async {
    // Mock API call
    await Future.delayed(const Duration(milliseconds: 200));
    
    _lovedProfiles.add(userId);
    _matches.removeWhere((profile) => profile.id == userId);
    notifyListeners();
    
    // 20% chance of mutual match for demo
    return DateTime.now().millisecond % 5 == 0;
  }

  // Pass profile
  Future<void> passProfile(String userId) async {
    // Mock API call
    await Future.delayed(const Duration(milliseconds: 200));
    
    _skippedProfiles.add(userId);
    _matches.removeWhere((profile) => profile.id == userId);
    notifyListeners();
  }

  // Get skipped profiles
  List<MatchProfile> getSkippedProfiles() {
    return _matches.where((profile) => _skippedProfiles.contains(profile.id)).toList();
  }

  // Get loved profiles
  List<MatchProfile> getLovedProfiles() {
    return _matches.where((profile) => _lovedProfiles.contains(profile.id)).toList();
  }

  // Remove from skipped (undo skip)
  void undoSkip(String userId) {
    _skippedProfiles.remove(userId);
    notifyListeners();
  }

  // Remove from loved (undo love)
  void undoLove(String userId) {
    _lovedProfiles.remove(userId);
    notifyListeners();
  }

  // Fetch sent interests
  Future<void> fetchSentInterests() async {
    final response = await _api.get('/matches/sent-interests');
    
    if (response.success) {
      final List<dynamic> data = response.data['interests'];
      _sentInterests = data.map((e) => Interest.fromJson(e)).toList();
      notifyListeners();
    }
  }

  // Fetch received interests
  Future<void> fetchReceivedInterests() async {
    final response = await _api.get('/matches/received-interests');
    
    if (response.success) {
      final List<dynamic> data = response.data['interests'];
      _receivedInterests = data.map((e) => Interest.fromJson(e)).toList();
      notifyListeners();
    }
  }

  // Accept interest
  Future<String?> acceptInterest(String interestId) async {
    final response = await _api.post('/matches/interests/$interestId/accept');
    
    if (response.success) {
      await fetchReceivedInterests();
      return response.data['chat_id'];
    }
    return null;
  }

  // Reject interest
  Future<void> rejectInterest(String interestId) async {
    final response = await _api.post('/matches/interests/$interestId/reject');
    
    if (response.success) {
      await fetchReceivedInterests();
    }
  }

  // Get compatibility score
  Future<CompatibilityScore?> getCompatibility(String userId) async {
    final response = await _api.get('/matches/compatibility/$userId');
    
    if (response.success) {
      return CompatibilityScore.fromJson(response.data);
    }
    return null;
  }
}

// Models
class MatchProfile {
  final String id;
  final String name;
  final int age;
  final String location;
  final String education;
  final String? photoUrl;
  final List<String> interests;
  final String? bio;
  final bool verified;
  final bool premium;

  MatchProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.location,
    required this.education,
    this.photoUrl,
    required this.interests,
    this.bio,
    required this.verified,
    required this.premium,
  });

  factory MatchProfile.fromJson(Map<String, dynamic> json) {
    return MatchProfile(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      location: json['location'],
      education: json['education'],
      photoUrl: json['photo_url'],
      interests: List<String>.from(json['interests'] ?? []),
      bio: json['bio'],
      verified: json['verified'] ?? false,
      premium: json['premium'] ?? false,
    );
  }
}

class Interest {
  final String id;
  final String userId;
  final String userName;
  final String? userPhoto;
  final String? message;
  final String status;
  final DateTime createdAt;

  Interest({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhoto,
    this.message,
    required this.status,
    required this.createdAt,
  });

  factory Interest.fromJson(Map<String, dynamic> json) {
    return Interest(
      id: json['id'],
      userId: json['user_id'],
      userName: json['user_name'],
      userPhoto: json['user_photo'],
      message: json['message'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class CompatibilityScore {
  final double score;
  final List<String> factors;

  CompatibilityScore({required this.score, required this.factors});

  factory CompatibilityScore.fromJson(Map<String, dynamic> json) {
    return CompatibilityScore(
      score: json['score'].toDouble(),
      factors: List<String>.from(json['factors'] ?? []),
    );
  }
}
