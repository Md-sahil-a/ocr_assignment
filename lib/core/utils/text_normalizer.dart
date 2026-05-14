class TextNormalizer {
  const TextNormalizer._();

  static String normalizeForNumbers(String value) {
    return value
        .replaceAll(RegExp('[OoQ]'), '0')
        .replaceAll(RegExp('[Il|]'), '1')
        .replaceAll(RegExp('[Ss]'), '5')
        .replaceAll(RegExp('[Bb]'), '8');
  }

  static List<String> meaningfulLines(String rawText) {
    return rawText
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }
}
