part of 'passbook_scanner_bloc.dart';

sealed class PassbookScannerEvent extends Equatable {
  const PassbookScannerEvent();

  @override
  List<Object?> get props => [];
}

final class PassbookScanRequested extends PassbookScannerEvent {
  const PassbookScanRequested(this.imagePath, {this.isTemporaryImage = true});

  final String imagePath;
  final bool isTemporaryImage;

  @override
  List<Object?> get props => [imagePath, isTemporaryImage];
}

final class PassbookGalleryScanRequested extends PassbookScannerEvent {
  const PassbookGalleryScanRequested();
}

final class PassbookScanResetRequested extends PassbookScannerEvent {
  const PassbookScanResetRequested();
}
