class ChatMessage {
  final int id;
  final int tripId;
  final int userId;
  final String userName;
  final String message;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.userName,
    required this.message,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      tripId: json['trip'],
      userId: json['user'],
      userName: json['user_name'] ?? 'Unknown',
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trip': tripId,
      'message': message,
    };
  }
}
