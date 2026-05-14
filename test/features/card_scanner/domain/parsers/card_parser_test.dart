import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/features/card_scanner/domain/parsers/card_parser.dart';

void main() {
  late CardParser parser;

  setUp(() {
    parser = const CardParser();
  });

  group('CardParser', () {
    test('extracts card number expiry and holder from noisy OCR', () {
      const rawText = '''
      GLOBE BANK
      4111 1111 1111 1111
      VALID THRU 12-29
      ALEX JOHNSON
      VISA PLATINUM
      ''';

      final result = parser.parseCard(rawText);

      expect(result.cardNumber, '4111111111111111');
      expect(result.maskedCardNumber, 'XXXX XXXX XXXX 1111');
      expect(result.expiryDate, '12/29');
      expect(result.cardHolderName, 'ALEX JOHNSON');
    });

    test('handles OCR confusion for O and I in numeric regions', () {
      const rawText = '''
      4I11-1111-1111-1111
      1229
      PRIYA SHARMA
      ''';

      final result = parser.parseCard(rawText);

      expect(result.cardNumber, '4111111111111111');
      expect(result.expiryDate, '12/29');
      expect(result.cardHolderName, 'PRIYA SHARMA');
    });

    test('ignores invalid card candidates among multiple number groups', () {
      const rawText = '''
      CUSTOMER 9988776655
      CARD 1234 5678 9012 3456
      REF 202512345678
      ''';

      final result = parser.parseCard(rawText);

      expect(result.cardNumber, isNull);
    });

    test('rejects expired card dates', () {
      const rawText = '''
      4111 1111 1111 1111
      VALID THRU 01/24
      ALEX JOHNSON
      ''';

      final result = parser.parseCard(rawText);

      expect(result.cardNumber, '4111111111111111');
      expect(result.expiryDate, isNull);
    });

    test('supports AMEX card length and duplicate spaces', () {
      const rawText = '''
      AMERICAN EXPRESS
      3782   822463   10005
      VALID 11/29
      MARIA FERNANDES
      ''';

      final result = parser.parseCard(rawText);

      expect(result.cardNumber, '378282246310005');
      expect(result.expiryDate, '11/29');
      expect(result.cardHolderName, 'MARIA FERNANDES');
    });

    test('marks partial card scans invalid at entity validation level', () {
      const rawText = '4111 1111 1111 1111';

      final result = parser.parseCard(rawText);

      expect(result.cardNumber, '4111111111111111');
      expect(result.validationMessage, contains('expiry or holder'));
      expect(result.isValidScan, isFalse);
    });
  });
}
