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

WebSocket: wss://api.aurum.com/ws/chat/{chat_id}
- Real-time messaging
- Typing indicators
- Read receipts
- Message delivery status

GET /messages/conversations
- Returns: {conversations: []}

GET /messages/{chat_id}
- Query: ?page=1&limit=50
- Returns: {messages: [], has_more}

POST /messages/{chat_id}/send
- Body: {content, type: 'text'|'image'|'voice'}
- Returns: {message_id, sent_at}

POST /messages/{message_id}/read
- Mark message as read
- Returns: {success}

POST /messages/{chat_id}/typing
- Send typing indicator
- Returns: {success}

DELETE /messages/{message_id}
- Delete message
- Returns: {success}

Python Implementation:
- Redis for real-time pub/sub
- PostgreSQL for message storage
- S3/MinIO for media files
- Message encryption (E2EE optional)
- Cost optimization: Archive old messages
*/

class MessageController extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();

  List<Conversation> _conversations = [];
  Map<String, List<Message>> _messages = {};
  Map<String, WebSocketChannel> _chatChannels = {};
  Map<String, bool> _typingStatus = {};

  List<Conversation> get conversations => _conversations;
  Map<String, List<Message>> get messages => _messages;
  Map<String, bool> get typingStatus => _typingStatus;

  // Fetch conversations
  Future<void> fetchConversations() async {
    final response = await _api.get('/messages/conversations');

    if (response.success) {
      final List<dynamic> data = response.data['conversations'];
      _conversations = data.map((e) => Conversation.fromJson(e)).toList();
      notifyListeners();
    }
  }

  // Connect to chat WebSocket
  Future<void> connectToChat(String chatId) async {
    if (_chatChannels.containsKey(chatId)) return;

    try {
      final token = _api.accessToken; // <-- fixed to public getter
      final baseUri = Uri.parse(AppConfig.baseUrl);
      final wsScheme = baseUri.scheme == 'https' ? 'wss' : 'ws';
      final host = baseUri.authority;
      final uri = Uri.parse('$wsScheme://$host/ws/chat/$chatId?token=$token');

      final channel = WebSocketChannel.connect(uri);
      _chatChannels[chatId] = channel;

      channel.stream.listen(
        (message) {
          final data = json.decode(message);
          _handleChatMessage(chatId, data);
        },
        onError: (error) {
          _chatChannels.remove(chatId);
          // Auto-reconnect
          Future.delayed(
              const Duration(seconds: 3), () => connectToChat(chatId));
        },
        onDone: () {
          _chatChannels.remove(chatId);
        },
      );
    } catch (e) {
      // Handle error
    }
  }

  // Disconnect from chat
  void disconnectFromChat(String chatId) {
    _chatChannels[chatId]?.sink.close(); // <-- fixed, sink is public
    _chatChannels.remove(chatId);
  }

  // Handle incoming chat message
  void _handleChatMessage(String chatId, Map<String, dynamic> data) {
    final type = data['type'];

    switch (type) {
      case 'message':
        final message = Message.fromJson(data['data']);
        if (!_messages.containsKey(chatId)) {
          _messages[chatId] = [];
        }
        _messages[chatId]!.insert(0, message);
        notifyListeners();
        break;

      case 'typing':
        _typingStatus[chatId] = data['is_typing'];
        notifyListeners();
        break;

      case 'read':
        _markMessagesAsRead(chatId, data['message_ids']);
        break;
    }
  }

  // Fetch messages for a chat
  Future<void> fetchMessages(String chatId, {int page = 1}) async {
    final response = await _api.get('/messages/$chatId', params: {
      'page': page.toString(),
      'limit': '50',
    });

    if (response.success) {
      final List<dynamic> data = response.data['messages'];
      final messages = data.map((e) => Message.fromJson(e)).toList();

      if (page == 1) {
        _messages[chatId] = messages;
      } else {
        _messages[chatId]?.addAll(messages);
      }
      notifyListeners();
    }
  }

  // Send message
  Future<bool> sendMessage(String chatId, String content,
      {String type = 'text'}) async {
    final response = await _api.post('/messages/$chatId/send', body: {
      'content': content,
      'type': type,
    });

    if (response.success) {
      // Message will be received via WebSocket
      return true;
    }
    return false;
  }

  // Send typing indicator
  Future<void> sendTypingIndicator(String chatId, bool isTyping) async {
    await _api.post('/messages/$chatId/typing', body: {'is_typing': isTyping});
  }

  // Mark message as read
  Future<void> markAsRead(String messageId) async {
    await _api.post('/messages/$messageId/read');
  }

  // Delete message
  Future<void> deleteMessage(String chatId, String messageId) async {
    final response = await _api.delete('/messages/$messageId');

    if (response.success) {
      _messages[chatId]?.removeWhere((m) => m.id == messageId);
      notifyListeners();
    }
  }

  // Mark messages as read (internal)
  void _markMessagesAsRead(String chatId, List<String> messageIds) {
    if (_messages.containsKey(chatId)) {
      for (var msg in _messages[chatId]!) {
        if (messageIds.contains(msg.id)) {
          msg.read = true;
        }
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (var channel in _chatChannels.values) {
      channel.sink.close();
    }
    super.dispose();
  }
}

// Models
class Conversation {
  final String id;
  final String userId;
  final String userName;
  final String? userPhoto;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhoto,
    this.lastMessage,
    this.lastMessageAt,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      userId: json['user_id'],
      userName: json['user_name'],
      userPhoto: json['user_photo'],
      lastMessage: json['last_message'],
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'])
          : null,
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final String type;
  bool read;
  final DateTime sentAt;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.type,
    required this.read,
    required this.sentAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      chatId: json['chat_id'],
      senderId: json['sender_id'],
      content: json['content'],
      type: json['type'],
      read: json['read'] ?? false,
      sentAt: DateTime.parse(json['sent_at']),
    );
  }
}
