import '../../../../core/utils/text_normalizer.dart';
import '../entities/bank_details.dart';

class PassbookParser {
  const PassbookParser();

  BankDetails parsePassbook(String rawText) {
    final lines = TextNormalizer.meaningfulLines(rawText);
    final ifsc = _extractIfsc(lines);
    final accountNumber = _extractAccountNumber(lines, ifsc);
    final holderName = _extractHolderName(lines);

    return BankDetails(
      accountHolderName: holderName,
      accountNumber: accountNumber,
      ifscCode: ifsc,
      rawText: rawText,
    );
  }

  String? _extractIfsc(List<String> lines) {
    final pattern = RegExp(r'^[A-Z]{4}[0O][A-Z0-9]{6}$');
    for (final line in lines) {
      final tokens = line
          .toUpperCase()
          .split(RegExp(r'[^A-Z0-9]+'))
          .where((token) => token.length == 11);
      for (final token in tokens) {
        final normalized = '${token.substring(0, 4)}0${token.substring(5)}';
        if (pattern.hasMatch(token) &&
            RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(normalized)) {
          return normalized;
        }
      }
    }
    return null;
  }

  String? _extractAccountNumber(List<String> lines, String? ifsc) {
    final candidates = <_AccountCandidate>[];
    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      final normalizedLine = TextNormalizer.normalizeForNumbers(line);
      final lower = line.toLowerCase();
      for (final match in RegExp(
        r'(?<![A-Z0-9])\d(?:[\s-]?\d){8,17}(?![A-Z0-9])',
      ).allMatches(normalizedLine)) {
        final value = match.group(0)!.replaceAll(RegExp(r'\D'), '');
        if (ifsc != null && ifsc.contains(value)) {
          continue;
        }
        if (RegExp(r'^(\d)\1+$').hasMatch(value)) {
          continue;
        }
        candidates.add(
          _AccountCandidate(value, _accountScore(value, lower, index)),
        );
      }
    }

    final unique = <String, _AccountCandidate>{};
    for (final candidate in candidates) {
      final existing = unique[candidate.value];
      if (existing == null || candidate.score > existing.score) {
        unique[candidate.value] = candidate;
      }
    }

    if (unique.isEmpty) return null;
    final sorted = unique.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return sorted.first.value;
  }

  int _accountScore(String value, String line, int lineIndex) {
    var score = 0;
    if (line.contains('account') ||
        line.contains('a/c') ||
        line.contains('acct')) {
      score += 40;
    }
    if (line.contains('number') || line.contains('no')) {
      score += 12;
    }
    if (line.contains('customer') ||
        line.contains('cif') ||
        line.contains('mobile') ||
        line.contains('phone') ||
        line.contains('reference') ||
        line.contains('ref')) {
      score -= 45;
    }
    if (line.contains('ifsc') ||
        line.contains('micr') ||
        line.contains('branch')) {
      score -= 20;
    }
    if (value.length >= 11 && value.length <= 16) {
      score += 12;
    }
    if (lineIndex < 12) {
      score += 4;
    }
    return score;
  }

  String? _extractHolderName(List<String> lines) {
    final labelledPatterns = [
      RegExp(
        r'(?:name|holder|customer name|account holder)\s*[:\-]\s*(.+)',
        caseSensitive: false,
      ),
      RegExp(r'(?:mr|mrs|ms|miss)\.?\s+([a-z][a-z\s.]+)', caseSensitive: false),
    ];

    for (final line in lines) {
      for (final pattern in labelledPatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          final cleaned = _cleanName(match.group(1)!);
          if (_isProbableName(cleaned)) return cleaned;
        }
      }
    }

    final candidates = <String>[];
    for (final line in lines.take(12)) {
      final cleaned = _cleanName(line);
      if (_isProbableName(cleaned)) candidates.add(cleaned);
    }

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => _holderScore(b).compareTo(_holderScore(a)));
    return candidates.first;
  }

  String _cleanName(String value) {
    return value
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z\s.]'), ' ')
        .replaceAll(
          RegExp(r'\b(NAME|HOLDER|CUSTOMER|ACCOUNT|A C|NO|NUMBER)\b'),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isProbableName(String value) {
    if (value.length < 5 || value.length > 40) return false;
    final words = value.split(' ');
    if (words.length < 2 || words.length > 5) return false;
    const blocked = {
      'BANK',
      'BRANCH',
      'IFSC',
      'MICR',
      'PASSBOOK',
      'SAVINGS',
      'CURRENT',
      'ADDRESS',
      'PHONE',
      'MOBILE',
      'EMAIL',
    };
    return !words.any(blocked.contains);
  }

  int _holderScore(String value) {
    final words = value.split(' ');
    var score = value.length;
    if (words.length == 2 || words.length == 3) score += 10;
    return score;
  }
}

class _AccountCandidate {
  const _AccountCandidate(this.value, this.score);

  final String value;
  final int score;
}
