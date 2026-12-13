import 'package:flutter_test/flutter_test.dart';
import 'package:katchny/core/utils/chat_history_manger.dart';
import 'package:katchny/database_manger/model/chat_message_dm.dart';
import 'package:katchny/database_manger/model/chat_thread_dm.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'Preview chat history preserves concurrent saves and is scoped to each user',
      () async {
    SharedPreferences.setMockInitialValues({});
    ChatThreadDm thread(String id, String text) => ChatThreadDm(
          id: id,
          messages: [
            ChatMessageDm(
                id: id,
                role: 'user',
                text: text,
                createdAt: DateTime(2026, 12, 10)),
          ],
        );

    await Future.wait([
      ChatHistoryManger.save('first', thread('one', 'Boxing')),
      ChatHistoryManger.save('first', thread('two', 'Swimming')),
      ChatHistoryManger.save('second', thread('three', 'Yoga')),
    ]);
    expect((await ChatHistoryManger.load('first')).map((entry) => entry.title),
        ['Swimming', 'Boxing']);
    expect((await ChatHistoryManger.load('second')).single.title, 'Yoga');

    await ChatHistoryManger.clear('first');
    expect(await ChatHistoryManger.load('first'), isEmpty);
    expect((await ChatHistoryManger.load('second')).single.title, 'Yoga');
  });
}
