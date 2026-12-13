import 'package:katchny/database_manger/model/chat_message_dm.dart';

class ChatThreadDm {
  const ChatThreadDm({required this.id, required this.messages});

  final String id;
  final List<ChatMessageDm> messages;

  String get title =>
      messages.firstWhere((message) => message.role == 'user').text;
  DateTime get updatedAt => messages.last.createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'messages': [
          for (final message in messages)
            {
              'id': message.id,
              'role': message.role,
              'text': message.text,
              'created_at': message.createdAt.millisecondsSinceEpoch,
            },
        ],
      };

  factory ChatThreadDm.fromJson(Map<String, dynamic> data) {
    return ChatThreadDm(
      id: data['id'] as String,
      messages: [
        for (final message in data['messages'] as List<dynamic>)
          ChatMessageDm(
            id: message['id'] as String,
            role: message['role'] as String,
            text: message['text'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(
                message['created_at'] as int),
          ),
      ],
    );
  }
}
