import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/presentation/screens/chat/chat_screen.dart';

void main() {
  testWidgets('Chat previews a message and its local coach reply',
      (tester) async {
    const style = TextStyle(fontSize: 14);
    AppStyles.title = style;
    AppStyles.subtitle = style;
    AppStyles.body = style;
    AppStyles.label = style;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => const MaterialApp(home: ChatScreen()),
      ),
    );

    final send = find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Send message');
    final composer = find.byType(TextField);
    expect(tester.widget<IconButton>(send).onPressed, isNull);

    await tester.enterText(composer, '  Make me a workout plan  ');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    final message = find.text('Make me a workout plan');
    final reply = find.text(StringsManger.aiCoachUnavailable);
    expect(message, findsOneWidget);
    expect(reply, findsOneWidget);
    expect(
        tester.getTopLeft(message).dy, lessThan(tester.getTopLeft(reply).dy));
    expect(tester.widget<TextField>(composer).controller!.text, isEmpty);
  });
}
