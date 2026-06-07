class Message {
  final String? id;
  final String conversationId;
  final String senderId;
  final String senderType; // 'user' or 'store'
  final String messageText;
  final String? imageUrl;
  final DateTime createdAt;

  Message({
    this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderType,
    required this.messageText,
    this.imageUrl,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      senderType: json['sender_type'],
      messageText: json['message_text'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversation_id': conversationId,
      'sender_id': senderId,
      'sender_type': senderType,
      'message_text': messageText,
      'image_url': imageUrl,
      if (id != null) 'id': id,
    };
  }

  bool get isFromUser => senderType == 'user';
  bool get isFromStore => senderType == 'store';
}

class Conversation {
  final String? id;
  final String userId;
  final String storeName;
  final String? storeAvatarUrl;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    this.id,
    required this.userId,
    required this.storeName,
    this.storeAvatarUrl,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      userId: json['user_id'],
      storeName: json['store_name'] ?? 'Mig Fashion Store',
      storeAvatarUrl: json['store_avatar_url'],
      lastMessage: json['last_message'],
      lastMessageTime: json['last_message_time'] != null
          ? DateTime.parse(json['last_message_time'])
          : null,
      unreadCount: json['unread_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'store_name': storeName,
      'store_avatar_url': storeAvatarUrl,
      if (id != null) 'id': id,
    };
  }
}


























