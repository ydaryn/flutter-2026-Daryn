import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_2_list/items.dart';
import 'package:warmup_2_list/main.dart';

void main() {
  group('ItemsModel', () {
    test('loads items → Loaded', () async {
      final model = ItemsModel(FakeItemRepository(delay: Duration.zero));
      await model.load();
      expect(model.state, isA<Loaded>());
      expect((model.state as Loaded).items, hasLength(3));
    });

    test('failure → Failed, retry → Loaded', () async {
      final repo = FakeItemRepository(delay: Duration.zero)..failNext = true;
      final model = ItemsModel(repo);
      await model.load();
      expect(model.state, isA<Failed>());
      await model.load();
      expect(model.state, isA<Loaded>());
    });

    test('no items → Empty', () async {
      final model =
          ItemsModel(FakeItemRepository(items: const [], delay: Duration.zero));
      await model.load();
      expect(model.state, isA<Empty>());
    });
  });

  testWidgets('spinner → error with Retry → list', (tester) async {
    final repo = FakeItemRepository(delay: const Duration(milliseconds: 100))
      ..failNext = true;
    await tester.pumpWidget(ListApp(repo: repo));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Milk'), findsOneWidget);
  });
}
