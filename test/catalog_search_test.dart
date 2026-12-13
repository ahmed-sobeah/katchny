import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katchny/presentation/screens/widgets/firestore_list.dart';

void main() {
  testWidgets('Changing the search filters the current Firestore snapshot', (
    tester,
  ) async {
    var subscriptions = 0;
    final results = StreamController<List<String>>(
      onListen: () => subscriptions++,
    );
    addTearDown(results.close);
    final stream = results.stream;

    Widget catalog(String query) => ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            home: Scaffold(
              body: FirestoreList<String>(
                stream: stream,
                filter: (name) => name.toLowerCase().contains(query),
                emptyMessage: 'No matches',
                itemBuilder: (context, name) => Text(name),
              ),
            ),
          ),
        );

    await tester.pumpWidget(catalog('box'));
    results.add(['Boxing', 'Yoga']);
    await tester.pump();
    expect(find.text('Boxing'), findsOneWidget);
    expect(find.text('Yoga'), findsNothing);

    await tester.pumpWidget(catalog('yog'));
    expect(find.text('Yoga'), findsOneWidget);
    expect(find.text('Boxing'), findsNothing);
    expect(subscriptions, 1);
  });
}
