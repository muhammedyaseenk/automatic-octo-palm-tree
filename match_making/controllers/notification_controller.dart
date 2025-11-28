import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../core/secure_api_client.dart';
import '../config/app_config.dart';

// DUMMY: WebSocket channel - install package: web_socket_channel: ^2.4.0
class WebSocketChannel {
  final DummyChannel _channel;

  WebSocketChannel._(this._channel);

  static WebSocketChannel connect(Uri uri) =>
      WebSocketChannel._(DummyChannel());

  Stream get stream => _channel.stream;
  DummySink get sink => _channel.sink;
}

class DummyChannel {
  Stream get stream => Stream.empty();
  DummySink get sink => DummySink();
}

class DummySink {
  void close() {}
}

/*
FastAPI Backend (WebSocket + REST):

WebSocket: wss://api.aurum.com/ws/notifications/{user_id}
- Real-time notification delivery
- Heartbeat every 30s
- Auto-reconnect on disconnect

GET /notifications
- Query: ?page=1&limit=20&unread_only=true
- Returns: {notifications: [], total, unread_count}

POST /notifications/{id}/read
- Mark notification as read
- Returns: {success: true}

POST /notifications/read-all
- Mark all as read
- Returns: {success: true}

DELETE /notifications/{id}
- Delete notification
- Returns: {success: true}

Python Implementation:
- Redis for real-time pub/sub
- PostgreSQL for persistence
- Firebase Cloud Messaging (FCM) for push
- WebSocket with JWT authentication

Required packages:
- firebase_messaging: ^14.0.0
- web_socket_channel: ^2.4.0
- flutter_local_notifications: ^16.0.0
*/

class NotificationController extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  WebSocketChannel? _channel;
  bool _isConnected = false;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isConnected => _isConnected;

  // Initialize WebSocket connection
  Future<void> connect(String userId) async {
    try {
      final token = _api.accessToken; // <-- fixed to public getter
        // Build websocket URL from AppConfig.baseUrl (supports dev/prod)
        final baseUri = Uri.parse(AppConfig.baseUrl);
        final wsScheme = baseUri.scheme == 'https' ? 'wss' : 'ws';
        final host = baseUri.authority; // host:port
        final uri = Uri.parse('$wsScheme://$host/ws/notifications/$userId?token=$token');

      _channel = WebSocketChannel.connect(uri);
      _isConnected = true;
      notifyListeners();

      _channel!.stream.listen(
        (message) {
          final data = json.decode(message);
          _handleNotification(data);
        },
        onError: (error) {
          _isConnected = false;
          notifyListeners();
          // Auto-reconnect after 5 seconds
          Future.delayed(const Duration(seconds: 5), () => connect(userId));
        },
        onDone: () {
          _isConnected = false;
          notifyListeners();
          // Auto-reconnect
          Future.delayed(const Duration(seconds: 5), () => connect(userId));
        },
      );
    } catch (e) {
      _isConnected = false;
      notifyListeners();
    }
  }

  // Disconnect WebSocket
  void disconnect() {
    _channel?.sink.close();
    _isConnected = false;
    notifyListeners();
  }

  // Handle incoming notification
  void _handleNotification(Map<String, dynamic> data) {
    final notification = NotificationModel.fromJson(data);
    _notifications.insert(0, notification);
    if (!notification.read) {
      _unreadCount++;
    }
    notifyListeners();

    // Show local notification
    _showLocalNotification(notification);
  }

  // Fetch notifications from API
  Future<void> fetchNotifications({int page = 1, bool unreadOnly = false}) async {
    final response = await _api.get('/notifications', params: {
      'page': page.toString(),
      'limit': '20',
      'unread_only': unreadOnly.toString(),
    });

    if (response.success) {
      final List<dynamic> data = response.data['notifications'];
      _notifications = data.map((e) => NotificationModel.fromJson(e)).toList();
      _unreadCount = response.data['unread_count'];
      notifyListeners();
    }
  }

  // Mark as read
  Future<void> markAsRead(String notificationId) async {
    final response = await _api.post('/notifications/$notificationId/read');

    if (response.success) {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1 && !_notifications[index].read) {
        _notifications[index] = _notifications[index].copyWith(read: true);
        _unreadCount--;
        notifyListeners();
      }
    }
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    final response = await _api.post('/notifications/read-all');

    if (response.success) {
      _notifications = _notifications.map((n) => n.copyWith(read: true)).toList();
      _unreadCount = 0;
      notifyListeners();
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    final response = await _api.delete('/notifications/$notificationId');

    if (response.success) {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        if (!_notifications[index].read) {
          _unreadCount--;
        }
        _notifications.removeAt(index);
        notifyListeners();
      }
    }
  }

  // DUMMY: Local notification - install: flutter_local_notifications: ^16.0.0
  void _showLocalNotification(NotificationModel notification) {
    if (kDebugMode) {
      print('📱 Notification: ${notification.title} - ${notification.body}');
    }
    // TODO: Implement flutter_local_notifications for mobile
  }
}

// Notification model
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool read;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    required this.createdAt,
    this.data,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      type: json['type'],
      read: json['read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      data: json['data'],
    );
  }

  NotificationModel copyWith({bool? read}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      read: read ?? this.read,
      createdAt: createdAt,
      data: data,
    );
  }
}
