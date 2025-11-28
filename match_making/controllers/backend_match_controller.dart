import 'package:flutter/foundation.dart';
import '../core/secure_api_client.dart';

/// Match Controller - Matches EXACT backend at app/domains/matching/api.py
class BackendMatchController extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();
  
  List<MatchProfile> _matches = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  List<MatchProfile> get matches => _matches;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String? get error => _error;

  /// GET /matching/recommendations?page=1&limit=20
  Future<void> fetchRecommendations({bool loadMore = false}) async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    if (!loadMore) {
      _currentPage = 1;
      _matches.clear();
    }

    final response = await _api.get('/matching/recommendations', params: {
      'page': _currentPage.toString(),
      'limit': '20',
    });

    _isLoading = false;

    if (response.success) {
      final searchResponse = SearchResponse.fromJson(response.data);
      
      if (loadMore) {
        _matches.addAll(searchResponse.matches);
      } else {
        _matches = searchResponse.matches;
      }
      
      _hasMore = searchResponse.hasNext;
      _currentPage++;
    } else {
      _error = response.error;
    }
    
    notifyListeners();
  }

  /// GET /matching/search with query params
  Future<void> searchMatches({
    int? minAge,
    int? maxAge,
    int? minHeight,
    int? maxHeight,
    String? country,
    String? state,
    String? city,
    List<String>? religion,
    List<String>? caste,
    List<String>? motherTongue,
    List<String>? maritalStatus,
    List<String>? occupation,
    int? minIncome,
    int? maxIncome,
    List<String>? diet,
    List<String>? smoking,
    List<String>? drinking,
    List<String>? education,
    String sortBy = 'relevance',
    bool loadMore = false,
  }) async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    if (!loadMore) {
      _currentPage = 1;
      _matches.clear();
    }

    final params = {
      'page': _currentPage.toString(),
      'limit': '20',
      'sort_by': sortBy,
    };

    if (minAge != null) params['min_age'] = minAge.toString();
    if (maxAge != null) params['max_age'] = maxAge.toString();
    if (minHeight != null) params['min_height'] = minHeight.toString();
    if (maxHeight != null) params['max_height'] = maxHeight.toString();
    if (country != null) params['country'] = country;
    if (state != null) params['state'] = state;
    if (city != null) params['city'] = city;
    if (religion != null) params['religion'] = religion.join(',');
    if (caste != null) params['caste'] = caste.join(',');
    if (motherTongue != null) params['mother_tongue'] = motherTongue.join(',');
    if (maritalStatus != null) params['marital_status'] = maritalStatus.join(',');
    if (occupation != null) params['occupation'] = occupation.join(',');
    if (minIncome != null) params['min_income'] = minIncome.toString();
    if (maxIncome != null) params['max_income'] = maxIncome.toString();
    if (diet != null) params['diet'] = diet.join(',');
    if (smoking != null) params['smoking'] = smoking.join(',');
    if (drinking != null) params['drinking'] = drinking.join(',');
    if (education != null) params['education'] = education.join(',');

    final response = await _api.get('/matching/search', params: params);

    _isLoading = false;

    if (response.success) {
      final searchResponse = SearchResponse.fromJson(response.data);
      
      if (loadMore) {
        _matches.addAll(searchResponse.matches);
      } else {
        _matches = searchResponse.matches;
      }
      
      _hasMore = searchResponse.hasNext;
      _currentPage++;
    } else {
      _error = response.error;
    }
    
    notifyListeners();
  }

  /// POST /matching/shortlist with body: {target_user_id: int}
  Future<bool> addToShortlist(int userId) async {
    final response = await _api.post('/matching/shortlist', body: {
      'target_user_id': userId,
    });
    
    if (response.success) {
      // Update local state
      final index = _matches.indexWhere((m) => m.userId == userId);
      if (index != -1) {
        _matches[index] = _matches[index].copyWith(isShortlisted: true);
        notifyListeners();
      }
      return true;
    }
    return false;
  }

  /// DELETE /matching/shortlist/{user_id}
  Future<bool> removeFromShortlist(int userId) async {
    final response = await _api.delete('/matching/shortlist/$userId');
    
    if (response.success) {
      final index = _matches.indexWhere((m) => m.userId == userId);
      if (index != -1) {
        _matches[index] = _matches[index].copyWith(isShortlisted: false);
        notifyListeners();
      }
      return true;
    }
    return false;
  }

  /// GET /matching/shortlisted
  Future<void> fetchShortlisted() async {
    _isLoading = true;
    notifyListeners();

    final response = await _api.get('/matching/shortlisted');
    
    _isLoading = false;

    if (response.success) {
      final searchResponse = SearchResponse.fromJson(response.data);
      _matches = searchResponse.matches;
    }
    
    notifyListeners();
  }

  void clearMatches() {
    _matches.clear();
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();
  }
}

/// MatchCard from backend schemas.py
class MatchProfile {
  final int userId;
  final String firstName;
  final String lastName;
  final int age;
  final int height;
  final String occupation;
  final String location;
  final String education;
  final String religion;
  final int? matchScore;
  final bool isShortlisted;
  final String? profileImage;

  MatchProfile({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.height,
    required this.occupation,
    required this.location,
    required this.education,
    required this.religion,
    this.matchScore,
    required this.isShortlisted,
    this.profileImage,
  });

  String get fullName => '$firstName $lastName';

  factory MatchProfile.fromJson(Map<String, dynamic> json) {
    return MatchProfile(
      userId: json['user_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      age: json['age'],
      height: json['height'],
      occupation: json['occupation'],
      location: json['location'],
      education: json['education'],
      religion: json['religion'],
      matchScore: json['match_score'],
      isShortlisted: json['is_shortlisted'] ?? false,
      profileImage: json['profile_image'],
    );
  }

  MatchProfile copyWith({bool? isShortlisted}) {
    return MatchProfile(
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      age: age,
      height: height,
      occupation: occupation,
      location: location,
      education: education,
      religion: religion,
      matchScore: matchScore,
      isShortlisted: isShortlisted ?? this.isShortlisted,
      profileImage: profileImage,
    );
  }
}

/// SearchResponse from backend schemas.py
class SearchResponse {
  final List<MatchProfile> matches;
  final int totalCount;
  final int page;
  final int totalPages;
  final bool hasNext;

  SearchResponse({
    required this.matches,
    required this.totalCount,
    required this.page,
    required this.totalPages,
    required this.hasNext,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    return SearchResponse(
      matches: (json['matches'] as List).map((e) => MatchProfile.fromJson(e)).toList(),
      totalCount: json['total_count'],
      page: json['page'],
      totalPages: json['total_pages'],
      hasNext: json['has_next'],
    );
  }
}