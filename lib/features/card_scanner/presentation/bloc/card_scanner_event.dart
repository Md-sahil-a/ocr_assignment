part of 'card_scanner_bloc.dart';

sealed class CardScannerEvent extends Equatable {
  const CardScannerEvent();

  @override
  List<Object?> get props => [];
}

final class CardScanRequested extends CardScannerEvent {
  const CardScanRequested(this.imagePath, {this.isTemporaryImage = true});

  final String imagePath;
  final bool isTemporaryImage;

  @override
  List<Object?> get props => [imagePath, isTemporaryImage];
}

final class CardScanResetRequested extends CardScannerEvent {
  const CardScanResetRequested();
}
