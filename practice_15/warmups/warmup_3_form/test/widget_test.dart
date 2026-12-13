import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_3_form/main.dart';
import 'package:warmup_3_form/validators.dart';

void main() {
  group('validateEmail', () {
    test('empty → asks for it', () {
      expect(validateEmail(''), 'Enter your email');
      expect(validateEmail(null), 'Enter your email');
    });
    test('no domain → invalid', () {
      expect(validateEmail('daryn@'), 'Not a valid email');
    });
    test('valid, spaces trimmed → null', () {
      expect(validateEmail('  daryn@kbtu.kz '), isNull);
    });
  });

  group('validateName', () {
    test('one letter → too short', () {
      expect(validateName('D'), 'At least 2 characters');
    });
    test('ok → null', () {
      expect(validateName('Daryn'), isNull);
    });
  });

  testWidgets('submit with empty fields shows both errors', (tester) async {
    await tester.pumpWidget(const FormApp());
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
  });
}
