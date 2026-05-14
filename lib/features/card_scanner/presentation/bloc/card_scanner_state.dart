part of 'card_scanner_bloc.dart';

sealed class CardScannerState extends Equatable {
  const CardScannerState();

  @override
  List<Object?> get props => [];
}

final class CardScannerInitial extends CardScannerState {
  const CardScannerInitial();
}

final class CardScannerLoading extends CardScannerState {
  const CardScannerLoading();
}

final class CardScannerSuccess extends CardScannerState {
  const CardScannerSuccess({
    required this.imagePath,
    required this.details,
    required this.isTemporaryImage,
  });

  final String imagePath;
  final CardDetails details;
  final bool isTemporaryImage;

  @override
  List<Object?> get props => [imagePath, details, isTemporaryImage];
}

final class CardScannerFailure extends CardScannerState {
  const CardScannerFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
