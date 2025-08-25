class Message {
  String fromId;
  String message;
  String read;
  String sent;
  String toId;
  Type type; // Change type to enum Type

  Message({
    required this.fromId,
    required this.message,
    required this.read,
    required this.sent,
    required this.toId,
    required this.type,
  });

  // Static method to create a Message object from a JSON map
  static Message fromJson(Map<String, dynamic> json) {
    return Message(
      fromId: json['fromId']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      read: json['read']?.toString() ?? '',
      sent: json['sent']?.toString() ?? '',
      toId: json['toId']?.toString() ?? '',
      type: json['type'] == Type.image.name ? Type.image : Type.text, // Fix type handling
    );
  }

  // Method to convert a Message object into a JSON map
  Map<String, dynamic> toJson() {
    return {
      'fromId': fromId,
      'message': message,
      'read': read,
      'sent': sent,
      'toId': toId,
      'type': type.name, // Convert enum to its name
    };
  }
}

// Enum for message types
enum Type { text, image}

// ai message
class AiMessage {
  String msg;
  final MessageType msgType;

  AiMessage({required this.msg, required this.msgType});
}

enum MessageType { user, bot }
