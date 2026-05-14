import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/features/passbook_scanner/domain/parsers/passbook_parser.dart';

void main() {
  late PassbookParser parser;

  setUp(() {
    parser = const PassbookParser();
  });

  group('PassbookParser', () {
    test('extracts labelled bank details from passbook text', () {
      const rawText = '''
      NATIONAL BANK OF INDIA
      Branch: MG Road
      Account Holder Name: RAHUL MEHTA
      A/C No: 123456789012
      IFSC: HDFC0001234
      Customer ID: 9080706050
      ''';

      final result = parser.parsePassbook(rawText);

      expect(result.accountHolderName, 'RAHUL MEHTA');
      expect(result.accountNumber, '123456789012');
      expect(result.ifscCode, 'HDFC0001234');
    });

    test('chooses account number over mobile and customer numbers', () {
      const rawText = '''
      IFSC CODE SBIN0004567
      Mobile 9876543210
      Customer ID 111222333444
      Account Number 456789012345678
      ANANYA RAO
      ''';

      final result = parser.parsePassbook(rawText);

      expect(result.accountNumber, '456789012345678');
      expect(result.ifscCode, 'SBIN0004567');
      expect(result.accountHolderName, 'ANANYA RAO');
    });

    test('deduplicates repeated account values', () {
      const rawText = '''
      Name: SANJAY KUMAR
      Account No 9876543210987
      Account Number 9876543210987
      IFSC: ICIC0000007
      ''';

      final result = parser.parsePassbook(rawText);

      expect(result.accountNumber, '9876543210987');
      expect(result.accountHolderName, 'SANJAY KUMAR');
      expect(result.ifscCode, 'ICIC0000007');
    });

    test('normalizes IFSC OCR mistake in fifth character', () {
      const rawText = '''
      Account Holder Name: NEHA VERMA
      Account Number 1234 5678 9012
      IFSC: SBINO004567
      ''';

      final result = parser.parsePassbook(rawText);

      expect(result.ifscCode, 'SBIN0004567');
      expect(result.accountNumber, '123456789012');
    });

    test('penalizes CIF and reference numbers', () {
      const rawText = '''
      Name: ARJUN NAIR
      CIF 999888777666
      Reference No 111222333444
      Account No 222333444555666
      IFSC: UTIB0001234
      ''';

      final result = parser.parsePassbook(rawText);

      expect(result.accountNumber, '222333444555666');
    });

    test('marks identifier-only scans invalid without holder name', () {
      const rawText = '''
      Account Number 456789012345
      IFSC HDFC0001234
      ''';

      final result = parser.parsePassbook(rawText);

      expect(result.accountNumber, '456789012345');
      expect(result.validationMessage, contains('holder name'));
      expect(result.isValidScan, isFalse);
    });
  });
}
