import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:warmup_1_counter/counter.dart';
import 'package:warmup_1_counter/main.dart';

void main() {
  test('Counter goes up and down and notifies', () {
    final counter = Counter();
    var calls = 0;
    counter.addListener(() => calls++);

    counter.increment();
    counter.increment();
    counter.decrement();

    expect(counter.value, 1);
    expect(calls, 3);
  });

  testWidgets('both screens show and change the same count', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => Counter(),
        child: const CounterApp(),
      ),
    );

    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Open second screen'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('second-count')), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('home-count'))).data,
      '1',
    );
  });
}
