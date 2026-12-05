import 'package:flutter_test/flutter_test.dart';
import 'package:voice_calculator/domain/models/calculator_models.dart';
import 'package:voice_calculator/domain/services/converters.dart';
import 'package:voice_calculator/domain/services/math_engine.dart';
import 'package:voice_calculator/domain/services/voice_parser.dart';

void main() {
  group('MathEngine', () {
    test('evaluates percentage addition and division', () {
      expect(MathEngine.evaluate('1,250 + 18%'), equals(1475));
      expect(MathEngine.evaluate('240 × 15% ÷ 4'), equals(9));
      expect(MathEngine.evaluate('2400 − 25%'), equals(1800));
    });

    test('evaluates square root and powers', () {
      expect(MathEngine.evaluate('sqrt(1440) * 5'), closeTo(189.7366, 0.001));
      expect(MathEngine.evaluate('2 ^ 5'), equals(32));
    });
  });

  group('Converters', () {
    test('converts feet, data, area, and temperature accurately', () {
      expect(
        Converters.convertLinear(1, 'ft', 'cm', Converters.lengthUnits),
        closeTo(30.48, 0.0001),
      );
      expect(
        Converters.convertLinear(512, 'MB', 'GB', Converters.dataUnits),
        closeTo(0.5, 0.0001),
      );
      expect(
        Converters.convertLinear(1000, 'sqft', 'sqm', Converters.areaUnits),
        closeTo(92.90304, 0.0001),
      );
      expect(Converters.convertTemperature(98.6, 'F', 'C'), closeTo(37.0, 0.05));
    });

    test('calculates BMI and Age', () {
      final bmi = Converters.calculateBmi(70, 175);
      expect(bmi.category, equals('Healthy'));
      expect(bmi.bmi, closeTo(22.86, 0.05));

      final age = Converters.calculateAge(
        DateTime(1998, 8, 15),
        referenceDate: DateTime(2026, 12, 4),
      );
      expect(age?.years, equals(28));
    });
  });

  group('VoiceParser', () {
    test('parses spoken tip split, currency, feet+inches, BMI, and discount', () {
      final tip = VoiceParser.parse(
        'Fifteen percent tip on two hundred forty dollars, split by four',
      );
      expect(tip.parsedExpression, equals('240 × 15% ÷ 4'));
      expect(tip.resultDisplay, equals(r'= $9.00 tip · $69.00 each'));

      final height = VoiceParser.parse('5 feet 8 inches in cm');
      expect(height.matchedConverter, equals(ConverterId.length));
      expect(height.resultDisplay, equals('= 172.72 cm'));

      final bmi = VoiceParser.parse('BMI for 70 kg and 175 cm');
      expect(bmi.matchedConverter, equals(ConverterId.bmi));

      final curr = VoiceParser.parse('Convert 150 USD to Euros and add 10%');
      expect(curr.matchedConverter, equals(ConverterId.currency));
      expect(curr.tags.length, equals(2));

      final disc = VoiceParser.parse('25% discount on 2400');
      expect(disc.matchedConverter, equals(ConverterId.discount));
    });

    test('extracts wake-word phrases including Hey Calc and Yeh Calc', () {
      expect(VoiceParser.extractWakeCommand('Hey Calc'), equals(''));
      expect(VoiceParser.extractWakeCommand('yeh calc'), equals(''));
      expect(
        VoiceParser.extractWakeCommand('hey calc 5 feet 8 inches in cm'),
        equals('5 feet 8 inches in cm'),
      );
      expect(
        VoiceParser.extractWakeCommand('ok calculator convert 150 USD to EUR'),
        equals('convert 150 USD to EUR'),
      );
      expect(VoiceParser.extractWakeCommand('calculate 25 plus 10'), isNull);
    });

    test('parses slow natural and Indian-English speech patterns', () {
      expect(VoiceParser.parse('5 point 5 times 2').numericValue, closeTo(11, 0.001));
      expect(VoiceParser.parse('10 into 5').numericValue, equals(50));
      expect(VoiceParser.parse('2 lakh plus 18 percent').numericValue, equals(236000));
      expect(VoiceParser.parse('subtract 25 from 100').numericValue, equals(75));
      expect(VoiceParser.parse('100 divide 4').numericValue, equals(25));
    });
  });
}
