class LuhnValidator {
  const LuhnValidator._();

  static bool isValidCard(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 13 || digits.length > 19) return false;
    if (RegExp(r'^(\d)\1+$').hasMatch(digits)) return false;

    var sum = 0;
    var doubleDigit = false;
    for (var index = digits.length - 1; index >= 0; index--) {
      var value = digits.codeUnitAt(index) - 48;
      if (doubleDigit) {
        value *= 2;
        if (value > 9) value -= 9;
      }
      sum += value;
      doubleDigit = !doubleDigit;
    }
    return sum % 10 == 0;
  }
}
