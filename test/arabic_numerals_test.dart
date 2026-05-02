import 'package:test/test.dart';
import 'package:words_of_light_game/utils/arabic_numerals.dart';

void main() {
  group('toArabicNumerals', () {
    test('converts 0 to ٠', () {
      expect(toArabicNumerals(0), '٠');
    });

    test('converts 1234 to ١٢٣٤', () {
      expect(toArabicNumerals(1234), '١٢٣٤');
    });

    test('handles negative numbers (preserves minus)', () {
      expect(toArabicNumerals(-5), '-٥');
    });

    test('every digit maps correctly', () {
      expect(toArabicNumerals(9876543210), '٩٨٧٦٥٤٣٢١٠');
    });
  });

  group('localizedNumber', () {
    test('Arabic locale uses Arabic-Indic digits', () {
      expect(localizedNumber(42, localeCode: 'ar'), '٤٢');
      expect(localizedNumber(42, localeCode: 'ar_SA'), '٤٢');
    });

    test('English locale uses Western digits', () {
      expect(localizedNumber(42, localeCode: 'en'), '42');
      expect(localizedNumber(42, localeCode: 'en_US'), '42');
    });
  });
}
