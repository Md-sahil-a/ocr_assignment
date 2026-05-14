import 'package:equatable/equatable.dart';

class CardDetails extends Equatable {
  const CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
    this.rawText = '',
  });

  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;
  final String rawText;

  String get maskedCardNumber {
    final digits = cardNumber?.replaceAll(RegExp(r'\D'), '');
    if (digits == null || digits.length < 4) return '';
    return 'XXXX XXXX XXXX ${digits.substring(digits.length - 4)}';
  }

  bool get hasMinimumData =>
      cardNumber != null || expiryDate != null || cardHolderName != null;

  String? get validationMessage {
    if (cardNumber == null) {
      return 'A valid card number was not detected. Retake with the full number visible.';
    }
    if (expiryDate == null && cardHolderName == null) {
      return 'Card number was detected, but expiry or holder name is missing.';
    }
    return null;
  }

  bool get isValidScan => validationMessage == null;

  @override
  List<Object?> get props => [cardNumber, expiryDate, cardHolderName, rawText];
}
