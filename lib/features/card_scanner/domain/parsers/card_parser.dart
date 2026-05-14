import '../../../../core/utils/luhn_validator.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/card_details.dart';

class CardParser {
  const CardParser();

  CardDetails parseCard(String rawText) {
    final lines = TextNormalizer.meaningfulLines(rawText);
    final normalized = TextNormalizer.normalizeForNumbers(rawText);
    final cardNumber = _extractCardNumber(normalized);
    final expiryDate = _extractExpiryDate(normalized, cardNumber);
    final holderName = _extractHolderName(lines, cardNumber, expiryDate);

    return CardDetails(
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cardHolderName: holderName,
      rawText: rawText,
    );
  }

  String? _extractCardNumber(String text) {
    final candidates = <String>{};

    for (final match in RegExp(r'(?:\d[ \t-]*){13,23}').allMatches(text)) {
      final digits = match.group(0)!.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 13 && digits.length <= 19) {
        candidates.add(digits);
      } else if (digits.length > 19) {
        for (final length in [19, 18, 17, 16, 15, 14, 13]) {
          for (var start = 0; start <= digits.length - length; start++) {
            candidates.add(digits.substring(start, start + length));
          }
        }
      }
    }

    final valid = candidates.where(LuhnValidator.isValidCard).toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return valid.isEmpty ? null : valid.first;
  }

  String? _extractExpiryDate(String text, String? cardNumber) {
    final candidates = <String>[];
    final separated = RegExp(r'\b(0[1-9]|1[0-2])\s*[/-]\s*(\d{2}|\d{4})\b');
    final compact = RegExp(r'\b(0[1-9]|1[0-2])(\d{2})\b');

    for (final match in separated.allMatches(text)) {
      candidates.add(_formatExpiry(match.group(1)!, match.group(2)!));
    }

    for (final match in compact.allMatches(text)) {
      final value = match.group(0)!;
      if (cardNumber != null && cardNumber.contains(value)) continue;
      candidates.add(_formatExpiry(match.group(1)!, match.group(2)!));
    }

    for (final candidate in candidates) {
      if (_isPlausibleExpiry(candidate)) return candidate;
    }
    return null;
  }

  String _formatExpiry(String month, String year) {
    final twoDigitYear = year.length == 4 ? year.substring(2) : year;
    return '$month/$twoDigitYear';
  }

  bool _isPlausibleExpiry(String expiry) {
    final parts = expiry.split('/');
    final month = int.tryParse(parts.first);
    final year = int.tryParse(parts.last);
    if (month == null || year == null || month < 1 || month > 12) return false;
    final now = DateTime.now();
    final fullYear = 2000 + year;
    final expiryEnd = DateTime(fullYear, month + 1, 0, 23, 59, 59);
    final latestAccepted = DateTime(now.year + 15, now.month + 1, 0);
    return expiryEnd.isAfter(now) && !expiryEnd.isAfter(latestAccepted);
  }

  String? _extractHolderName(
    List<String> lines,
    String? cardNumber,
    String? expiryDate,
  ) {
    const blockedWords = {
      'VALID',
      'THRU',
      'GOOD',
      'UNTIL',
      'DEBIT',
      'CREDIT',
      'CARD',
      'VISA',
      'MASTER',
      'RUPAY',
      'MAESTRO',
      'AMERICAN',
      'EXPRESS',
      'DISCOVER',
      'BANK',
      'GLOBAL',
      'GLOBE',
      'PLATINUM',
      'GOLD',
      'CLASSIC',
      'SIGNATURE',
      'EXPIRY',
      'EXPIRES',
    };

    final candidates = <String>[];
    for (final line in lines) {
      final upper = line.toUpperCase();
      final numberLike = TextNormalizer.normalizeForNumbers(
        upper,
      ).replaceAll(RegExp(r'\D'), '');
      if (numberLike.length >= 4) continue;
      if (cardNumber != null &&
          upper.contains(cardNumber.substring(cardNumber.length - 4))) {
        continue;
      }
      if (expiryDate != null &&
          upper.contains(expiryDate.replaceAll('/', ''))) {
        continue;
      }

      final cleaned = upper
          .replaceAll(RegExp(r'[^A-Z\s.]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (cleaned.length < 5) continue;
      final words = cleaned.split(' ');
      if (words.length < 2 || words.length > 5) continue;
      if (words.any(blockedWords.contains)) continue;
      if (words.every((word) => word.length <= 1)) continue;
      candidates.add(cleaned);
    }

    if (candidates.isEmpty) return null;
    candidates.sort(
      (a, b) => _nameScore(b, lines).compareTo(_nameScore(a, lines)),
    );
    return candidates.first;
  }

  int _nameScore(String value, List<String> lines) {
    final words = value.split(' ');
    var score = value.length;
    if (words.length == 2 || words.length == 3) score += 10;
    if (value.contains('.')) score -= 4;
    final lineIndex = lines.indexWhere(
      (line) => line.toUpperCase().contains(value),
    );
    if (lineIndex >= lines.length ~/ 2) score += 6;
    return score;
  }
}
