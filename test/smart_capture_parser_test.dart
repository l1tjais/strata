import 'package:flutter_test/flutter_test.dart';
import 'package:strata/domain/use_cases/smart_capture_parser.dart';

void main() {
  test('parses weight, money rules, kcal/protein, screen check-ins, and notes', () {
    final weight = parseSmartCapture('78.2 kg');
    expect(weight, isNotNull);
    expect(weight!.pillarId, 'body');
    expect(weight.category, 'weight');
    expect(weight.title, contains('78.2 kg'));

    final grocery = parseSmartCapture('45 lei Lidl');
    expect(grocery, isNotNull);
    expect(grocery!.pillarId, 'money');
    expect(grocery.title, contains('Groceries'));
    expect(grocery.detail, contains('Rule matched'));

    final food = parseSmartCapture('620 kcal 52p');
    expect(food, isNotNull);
    expect(food!.pillarId, 'body');
    expect(food.category, 'food');
    expect(food.title, contains('620 kcal'));
    expect(food.title, contains('52g P'));

    final screen = parseSmartCapture('90m PC gaming');
    expect(screen, isNotNull);
    expect(screen!.pillarId, 'mind');
    expect(screen.category, 'screen');

    final note = parseSmartCapture('Remember to call Alex');
    expect(note, isNotNull);
    expect(note!.category, 'note');
    expect(parseSmartCapture('   '), isNull);
  });
}
