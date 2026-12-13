import 'dart:convert';

import 'package:katchny/database_manger/model/chat_thread_dm.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatHistoryManger {
  ChatHistoryManger._();

  static String _key(String userId) => 'chat-preview-history.$userId';
  static Future<void> _pending = Future<void>.value();

  static Future<List<ChatThreadDm>> load(String userId) async {
    await _pending;
    final prefs = await SharedPreferences.getInstance();
    return _read(prefs, userId);
  }

  static Future<void> save(String userId, ChatThreadDm thread) {
    return _change(
        userId,
        (threads) => [
              thread,
              ...threads.where((other) => other.id != thread.id),
            ].take(30).toList());
  }

  static Future<void> remove(String userId, String threadId) => _change(userId,
      (threads) => threads.where((thread) => thread.id != threadId).toList());

  static Future<void> clear(String userId) => _change(userId, (threads) => []);

  static List<ChatThreadDm> _read(SharedPreferences prefs, String userId) {
    final saved = prefs.getStringList(_key(userId)) ?? const [];
    return [
      for (final item in saved)
        ChatThreadDm.fromJson(jsonDecode(item) as Map<String, dynamic>),
    ];
  }

  static Future<void> _change(
      String userId, List<ChatThreadDm> Function(List<ChatThreadDm>) update) {
    final result = _pending.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      final threads = update(_read(prefs, userId));
      final entries =
          threads.map((thread) => jsonEncode(thread.toJson())).toList();
      final saved = entries.isEmpty
          ? await prefs.remove(_key(userId))
          : await prefs.setStringList(_key(userId), entries);
      if (!saved) throw StateError('Could not save chat history.');
    });
    _pending =
        result.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return result;
  }
}
