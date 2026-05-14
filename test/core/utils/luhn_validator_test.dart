import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/core/utils/luhn_validator.dart';

void main() {
  group('LuhnValidator', () {
    test('accepts valid card numbers', () {
      expect(LuhnValidator.isValidCard('4111 1111 1111 1111'), isTrue);
      expect(LuhnValidator.isValidCard('4222222222222'), isTrue);
      expect(LuhnValidator.isValidCard('30569309025904'), isTrue);
      expect(LuhnValidator.isValidCard('5555-5555-5555-4444'), isTrue);
      expect(LuhnValidator.isValidCard('378282246310005'), isTrue);
      expect(LuhnValidator.isValidCard('4000000000000000006'), isTrue);
    });

    test('rejects invalid and repeated card numbers', () {
      expect(LuhnValidator.isValidCard('4111111111111112'), isFalse);
      expect(LuhnValidator.isValidCard('0000000000000000'), isFalse);
      expect(LuhnValidator.isValidCard('1234'), isFalse);
      expect(LuhnValidator.isValidCard('   '), isFalse);
      expect(LuhnValidator.isValidCard('not-a-card'), isFalse);
    });
  });
}
