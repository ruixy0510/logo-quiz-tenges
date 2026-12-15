import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logo_quiz/main.dart';

void main() {
  test('Brand matching ignores spacing, punctuation, and case', () {
    final b = Brand({
      'id': 'mcdonalds',
      'name': "McDonald's",
      'category': 'Хоол',
      'hint': 'M',
    });
    expect(b.accepts('  MCDONALDS '), isTrue);
    expect(b.accepts('Apple'), isFalse);
  });
  test('Progress round trip preserves coins and solved attempts', () {
    final p = Progress.from(
      const Progress(
        coins: 70,
        solved: {'apple': 2},
        daily: '2026-12-15',
      ).json(),
    );
    expect(p.coins, 70);
    expect(p.solved['apple'], 2);
    expect(p.daily, '2026-12-15');
  });
  testWidgets('A real game accepts Apple and saves the win', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LogoQuiz());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Лого таах'));
    await tester.tap(find.text('Лого таах'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Apple');
    await tester.ensureVisible(find.text('Хариултаа шалгах'));
    await tester.tap(find.text('Хариултаа шалгах'));
    await tester.pumpAndSettle();
    expect(find.text('Маш сайн!'), findsOneWidget);
    expect(find.text('Apple'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('logoQuizTengesV1'), contains('apple'));
    expect(tester.takeException(), isNull);
  });
}
