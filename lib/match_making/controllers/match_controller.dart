import 'package:flutter/foundation.dart';
import 'api_service.dart';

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
  final ApiService _api = ApiService();
  
  List<MatchProfile> _matches = [];
  List<MatchProfile> _dailyMatches = [];
  List<Interest> _sentInterests = [];
  List<Interest> _receivedInterests = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;

  List<MatchProfile> get matches => _matches;
  List<MatchProfile> get dailyMatches => _dailyMatches;
  List<Interest> get sentInterests => _sentInterests;
  List<Interest> get receivedInterests => _receivedInterests;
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

    final response = await _api.get('/matches/discover', params: {
      'page': _currentPage.toString(),
      'limit': '20',
      if (filters != null) 'filters': filters.toString(),
    });

    _isLoading = false;

    if (response.success) {
      final List<dynamic> data = response.data['matches'];
      final newMatches = data.map((e) => MatchProfile.fromJson(e)).toList();
      
      if (loadMore) {
        _matches.addAll(newMatches);
      } else {
        _matches = newMatches;
      }
      
      _hasMore = response.data['has_more'];
      _currentPage++;
      notifyListeners();
    }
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
    final response = await _api.post('/matches/$userId/like');
    
    if (response.success && response.data['is_mutual']) {
      // Mutual match - show celebration
      return true;
    }
    return false;
  }

  // Pass profile
  Future<void> passProfile(String userId) async {
    await _api.post('/matches/$userId/pass');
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
