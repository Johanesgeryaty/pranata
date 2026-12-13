import 'chat_answer.dart';

final class ChatTurn {
  const ChatTurn({required this.role, required this.text});
  final String role;
  final String text;
}

abstract interface class ChatRepository {
  Future<ChatAnswer> send(List<ChatTurn> messages, {JsonMap? docContext});
}
