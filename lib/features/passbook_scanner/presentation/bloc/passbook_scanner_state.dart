part of 'passbook_scanner_bloc.dart';

sealed class PassbookScannerState extends Equatable {
  const PassbookScannerState();

  @override
  List<Object?> get props => [];
}

final class PassbookScannerInitial extends PassbookScannerState {
  const PassbookScannerInitial();
}

final class PassbookScannerLoading extends PassbookScannerState {
  const PassbookScannerLoading();
}

final class PassbookScannerSuccess extends PassbookScannerState {
  const PassbookScannerSuccess({
    required this.imagePath,
    required this.details,
    required this.isTemporaryImage,
  });

  final String imagePath;
  final BankDetails details;
  final bool isTemporaryImage;

  @override
  List<Object?> get props => [imagePath, details, isTemporaryImage];
}

final class PassbookScannerFailure extends PassbookScannerState {
  const PassbookScannerFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
