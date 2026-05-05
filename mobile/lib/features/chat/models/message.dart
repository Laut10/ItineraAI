class Message {
  final String id;
  final String tripId;
  final String userId;
  final String content;
  final DateTime createdAt;
  final MessageUser user;

  const Message({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.content,
    required this.createdAt,
    required this.user,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        userId: json['userId'] as String,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        user: MessageUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}

class MessageUser {
  final String id;
  final String name;
  final String? avatarUrl;

  const MessageUser({required this.id, required this.name, this.avatarUrl});

  factory MessageUser.fromJson(Map<String, dynamic> json) => MessageUser(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarUrl: json['avatarUrl'] as String?,
      );
}
