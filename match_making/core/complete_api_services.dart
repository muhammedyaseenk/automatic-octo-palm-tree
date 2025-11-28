import 'package:flutter/foundation.dart';
import 'secure_api_client.dart';

// ==================== PROFILES SERVICE ====================
class ProfileService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  FullProfile? _myProfile;
  FullProfile? get myProfile => _myProfile;

  Future<FullProfile?> getMyProfile() async {
    final response = await _api.get('/profiles/me');
    if (response.success) {
      _myProfile = FullProfile.fromJson(response.data);
      notifyListeners();
      return _myProfile;
    }
    return null;
  }

  Future<DashboardData?> getDashboard() async {
    final response = await _api.get('/profiles/dashboard');
    return response.success ? DashboardData.fromJson(response.data) : null;
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    final response = await _api.post('/profiles/me', body: updates);
    if (response.success) {
      await getMyProfile();
      return true;
    }
    return false;
  }

  Future<FullProfile?> getUserProfile(int userId) async {
    final response = await _api.get('/profiles/$userId');
    return response.success ? FullProfile.fromJson(response.data) : null;
  }
}

// ==================== ENGAGEMENT SERVICE ====================
class EngagementService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  UserLimits? _limits;
  UserLimits? get limits => _limits;

  Future<bool> requestContactAccess(int targetUserId) async {
    final response = await _api.post('/engagement/contact/request', body: {'target_user_id': targetUserId});
    return response.success;
  }

  Future<ContactAccessCheck?> checkContactAccess(int targetUserId) async {
    final response = await _api.get('/engagement/contact/check/$targetUserId');
    return response.success ? ContactAccessCheck.fromJson(response.data) : null;
  }

  Future<UserLimits?> getUserLimits() async {
    final response = await _api.get('/engagement/limits');
    if (response.success) {
      _limits = UserLimits.fromJson(response.data);
      notifyListeners();
      return _limits;
    }
    return null;
  }

  Future<bool> trackProfileView(int targetUserId) async {
    final response = await _api.post('/engagement/track/profile-view/$targetUserId');
    if (response.success) {
      await getUserLimits();
      return true;
    }
    return false;
  }

  Future<bool> trackInterest(int targetUserId) async {
    final response = await _api.post('/engagement/track/interest/$targetUserId');
    if (response.success) {
      await getUserLimits();
      return true;
    }
    return false;
  }
}

// ==================== ONBOARDING SERVICE ====================
class OnboardingService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  Future<SignupResponse?> signup(Map<String, dynamic> signupData) async {
    final response = await _api.post('/onboarding/signup', body: signupData);
    return response.success ? SignupResponse.fromJson(response.data) : null;
  }

  Future<bool> completeProfile(int userId, Map<String, dynamic> profileData) async {
    final response = await _api.post('/onboarding/complete-profile/$userId', body: profileData);
    return response.success;
  }

  Future<VerificationStatus?> getVerificationStatus(int userId) async {
    final response = await _api.get('/onboarding/verification-status/$userId');
    return response.success ? VerificationStatus.fromJson(response.data) : null;
  }
}

// ==================== NOTIFICATIONS SERVICE ====================
class NotificationService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  List<NotificationItem> _notifications = [];
  int _unreadCount = 0;

  List<NotificationItem> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  Future<void> fetchNotifications({int skip = 0, int limit = 50}) async {
    final response = await _api.get('/notifications', params: {
      'skip': skip.toString(),
      'limit': limit.toString(),
    });
    
    if (response.success) {
      _notifications = (response.data as List).map((e) => NotificationItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> getUnreadCount() async {
    final response = await _api.get('/notifications/unread-count');
    if (response.success) {
      _unreadCount = response.data['unread_count'];
      notifyListeners();
    }
  }

  Future<bool> markAsRead(List<int> notificationIds) async {
    final response = await _api.post('/notifications/mark-read', body: {'notification_ids': notificationIds});
    if (response.success) {
      await getUnreadCount();
      return true;
    }
    return false;
  }
}

// ==================== CHAT SERVICE ====================
class ChatService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  List<Conversation> _conversations = [];
  List<Conversation> get conversations => _conversations;

  Future<void> fetchConversations() async {
    final response = await _api.get('/chat/conversations');
    if (response.success) {
      _conversations = (response.data as List).map((e) => Conversation.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<List<ChatMessage>> getMessages(int conversationId, {int skip = 0, int limit = 50}) async {
    final response = await _api.get('/chat/conversations/$conversationId/messages', params: {
      'skip': skip.toString(),
      'limit': limit.toString(),
    });
    return response.success ? (response.data as List).map((e) => ChatMessage.fromJson(e)).toList() : [];
  }

  Future<int?> startConversation(int userId) async {
    final response = await _api.post('/chat/conversations/$userId');
    return response.success ? response.data['conversation_id'] : null;
  }

  Future<ChatMessage?> sendMessage(int conversationId, String content) async {
    final response = await _api.post('/chat/messages', body: {
      'conversation_id': conversationId,
      'content': content,
    });
    return response.success ? ChatMessage.fromJson(response.data) : null;
  }

  Future<bool> markMessagesRead(int conversationId) async {
    final response = await _api.post('/chat/conversations/$conversationId/read');
    return response.success;
  }
}

// ==================== MODERATION SERVICE ====================
class ModerationService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  Future<bool> reportUser(int userId, String reason, String? details) async {
    final response = await _api.post('/moderation/report', body: {
      'reported_user_id': userId,
      'reason': reason,
      if (details != null) 'details': details,
    });
    return response.success;
  }

  Future<bool> blockUser(int userId, String? reason) async {
    final response = await _api.post('/moderation/block', body: {
      'blocked_user_id': userId,
      if (reason != null) 'reason': reason,
    });
    return response.success;
  }

  Future<bool> unblockUser(int userId) async {
    final response = await _api.delete('/moderation/block/$userId');
    return response.success;
  }

  Future<List<dynamic>> getMyReports() async {
    final response = await _api.get('/moderation/my-reports');
    return response.success ? response.data['reports'] : [];
  }

  Future<List<dynamic>> getMyBlocks() async {
    final response = await _api.get('/moderation/my-blocks');
    return response.success ? response.data['blocked_users'] : [];
  }
}

// ==================== DATA MODELS ====================

class FullProfile {
  final int userId;
  final String firstName;
  final String lastName;
  final int age;
  final String gender;
  final String maritalStatus;
  final int height;
  final int? weight;
  final String complexion;
  final String bodyType;
  final String? bloodGroup;
  final String location;
  final String? nativePlace;
  final String religion;
  final String? caste;
  final String motherTongue;
  final String diet;
  final String smoking;
  final String drinking;
  final String education;
  final String occupation;
  final String? company;
  final int? annualIncome;
  final String familyType;
  final String familyStatus;
  final List<String> profileImages;
  final bool isVerified;
  final DateTime? lastActive;

  FullProfile({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.gender,
    required this.maritalStatus,
    required this.height,
    this.weight,
    required this.complexion,
    required this.bodyType,
    this.bloodGroup,
    required this.location,
    this.nativePlace,
    required this.religion,
    this.caste,
    required this.motherTongue,
    required this.diet,
    required this.smoking,
    required this.drinking,
    required this.education,
    required this.occupation,
    this.company,
    this.annualIncome,
    required this.familyType,
    required this.familyStatus,
    required this.profileImages,
    required this.isVerified,
    this.lastActive,
  });

  factory FullProfile.fromJson(Map<String, dynamic> json) {
    return FullProfile(
      userId: json['user_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      age: json['age'],
      gender: json['gender'],
      maritalStatus: json['marital_status'],
      height: json['height'],
      weight: json['weight'],
      complexion: json['complexion'],
      bodyType: json['body_type'],
      bloodGroup: json['blood_group'],
      location: json['location'],
      nativePlace: json['native_place'],
      religion: json['religion'],
      caste: json['caste'],
      motherTongue: json['mother_tongue'],
      diet: json['diet'],
      smoking: json['smoking'],
      drinking: json['drinking'],
      education: json['education'],
      occupation: json['occupation'],
      company: json['company'],
      annualIncome: json['annual_income'],
      familyType: json['family_type'],
      familyStatus: json['family_status'],
      profileImages: List<String>.from(json['profile_images'] ?? []),
      isVerified: json['is_verified'],
      lastActive: json['last_active'] != null ? DateTime.parse(json['last_active']) : null,
    );
  }
}

class DashboardData {
  final ProfileSummary profileSummary;
  final int profileCompletion;
  final int recentViews;
  final int shortlistedCount;
  final int messagesCount;
  final int suggestionsCount;
  final String verificationStatus;

  DashboardData({
    required this.profileSummary,
    required this.profileCompletion,
    required this.recentViews,
    required this.shortlistedCount,
    required this.messagesCount,
    required this.suggestionsCount,
    required this.verificationStatus,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      profileSummary: ProfileSummary.fromJson(json['profile_summary']),
      profileCompletion: json['profile_completion'],
      recentViews: json['recent_views'],
      shortlistedCount: json['shortlisted_count'],
      messagesCount: json['messages_count'],
      suggestionsCount: json['suggestions_count'],
      verificationStatus: json['verification_status'],
    );
  }
}

class ProfileSummary {
  final int userId;
  final String firstName;
  final String lastName;
  final int age;
  final int height;
  final String occupation;
  final String location;
  final String? profileImage;

  ProfileSummary({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.height,
    required this.occupation,
    required this.location,
    this.profileImage,
  });

  factory ProfileSummary.fromJson(Map<String, dynamic> json) {
    return ProfileSummary(
      userId: json['user_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      age: json['age'],
      height: json['height'],
      occupation: json['occupation'],
      location: json['location'],
      profileImage: json['profile_image'],
    );
  }
}

class ContactAccessCheck {
  final bool canView;
  final String reason;
  final bool requiresUpgrade;

  ContactAccessCheck({
    required this.canView,
    required this.reason,
    required this.requiresUpgrade,
  });

  factory ContactAccessCheck.fromJson(Map<String, dynamic> json) {
    return ContactAccessCheck(
      canView: json['can_view'],
      reason: json['reason'],
      requiresUpgrade: json['requires_upgrade'] ?? false,
    );
  }
}

class UserLimits {
  final LimitInfo profileViews;
  final LimitInfo interests;
  final Map<String, dynamic> features;

  UserLimits({
    required this.profileViews,
    required this.interests,
    required this.features,
  });

  factory UserLimits.fromJson(Map<String, dynamic> json) {
    return UserLimits(
      profileViews: LimitInfo.fromJson(json['profile_views']),
      interests: LimitInfo.fromJson(json['interests']),
      features: json['features'] ?? {},
    );
  }
}

class LimitInfo {
  final int remaining;
  final bool unlimited;

  LimitInfo({required this.remaining, required this.unlimited});

  factory LimitInfo.fromJson(Map<String, dynamic> json) {
    return LimitInfo(
      remaining: json['remaining'],
      unlimited: json['unlimited'],
    );
  }
}

class SignupResponse {
  final int userId;
  final String message;
  final String nextStep;

  SignupResponse({
    required this.userId,
    required this.message,
    required this.nextStep,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      userId: json['user_id'],
      message: json['message'],
      nextStep: json['next_step'],
    );
  }
}

class VerificationStatus {
  final int userId;
  final bool adminApproved;
  final String verificationStatus;
  final String? adminNotes;
  final String? submittedAt;
  final String? reviewedAt;

  VerificationStatus({
    required this.userId,
    required this.adminApproved,
    required this.verificationStatus,
    this.adminNotes,
    this.submittedAt,
    this.reviewedAt,
  });

  factory VerificationStatus.fromJson(Map<String, dynamic> json) {
    return VerificationStatus(
      userId: json['user_id'],
      adminApproved: json['admin_approved'],
      verificationStatus: json['verification_status'],
      adminNotes: json['admin_notes'],
      submittedAt: json['submitted_at'],
      reviewedAt: json['reviewed_at'],
    );
  }
}

class NotificationItem {
  final int id;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      type: json['type'],
      title: json['title'],
      message: json['message'],
      isRead: json['is_read'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class Conversation {
  final int id;
  final int participantId;
  final String participantName;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.participantId,
    required this.participantName,
    this.lastMessage,
    this.lastMessageAt,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      participantId: json['participant_id'],
      participantName: json['participant_name'],
      lastMessage: json['last_message'],
      lastMessageAt: json['last_message_at'] != null ? DateTime.parse(json['last_message_at']) : null,
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}

class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    required this.isRead,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      content: json['content'],
      createdAt: DateTime.parse(json['created_at']),
      isRead: json['is_read'] ?? false,
    );
  }
}