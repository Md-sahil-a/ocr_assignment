import 'package:equatable/equatable.dart';

class BankDetails extends Equatable {
  const BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.rawText = '',
  });

  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;
  final String rawText;

  bool get hasMinimumData =>
      accountHolderName != null || accountNumber != null || ifscCode != null;

  String? get validationMessage {
    if (accountNumber == null && ifscCode == null) {
      return 'Account number or IFSC was not detected. Retake the account details page.';
    }
    if (accountHolderName == null) {
      return 'Bank identifiers were detected, but account holder name is missing.';
    }
    return null;
  }

  bool get isValidScan => validationMessage == null;

  @override
  List<Object?> get props => [
    accountHolderName,
    accountNumber,
    ifscCode,
    rawText,
  ];
}
