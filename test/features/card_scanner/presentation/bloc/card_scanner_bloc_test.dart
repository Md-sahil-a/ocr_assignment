import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/core/errors/app_exception.dart';
import 'package:smart_ocr_scanner/features/card_scanner/domain/entities/card_details.dart';
import 'package:smart_ocr_scanner/features/card_scanner/domain/repositories/card_scan_repository.dart';
import 'package:smart_ocr_scanner/features/card_scanner/domain/usecases/scan_card_usecase.dart';
import 'package:smart_ocr_scanner/features/card_scanner/presentation/bloc/card_scanner_bloc.dart';

void main() {
  group('CardScannerBloc', () {
    blocTest<CardScannerBloc, CardScannerState>(
      'emits loading and success for a valid card scan',
      build: () => CardScannerBloc(
        ScanCardUseCase(
          _FakeCardScanRepository(
            (_) async => const CardDetails(
              cardNumber: '4111111111111111',
              expiryDate: '12/29',
              cardHolderName: 'ALEX JOHNSON',
            ),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const CardScanRequested('/tmp/card.jpg', isTemporaryImage: false),
      ),
      expect: () => [
        const CardScannerLoading(),
        const CardScannerSuccess(
          imagePath: '/tmp/card.jpg',
          details: CardDetails(
            cardNumber: '4111111111111111',
            expiryDate: '12/29',
            cardHolderName: 'ALEX JOHNSON',
          ),
          isTemporaryImage: false,
        ),
      ],
    );

    blocTest<CardScannerBloc, CardScannerState>(
      'emits failure when strict validation fails',
      build: () => CardScannerBloc(
        ScanCardUseCase(
          _FakeCardScanRepository(
            (_) async => const CardDetails(cardNumber: '4111111111111111'),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const CardScanRequested('/tmp/card.jpg', isTemporaryImage: false),
      ),
      expect: () => [const CardScannerLoading(), isA<CardScannerFailure>()],
    );

    blocTest<CardScannerBloc, CardScannerState>(
      'maps app exceptions to failure state',
      build: () => CardScannerBloc(
        ScanCardUseCase(
          _FakeCardScanRepository(
            (_) async => throw const OcrException('OCR failed'),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const CardScanRequested('/tmp/card.jpg', isTemporaryImage: false),
      ),
      expect: () => [
        const CardScannerLoading(),
        const CardScannerFailure('OCR failed'),
      ],
    );
  });
}

class _FakeCardScanRepository implements CardScanRepository {
  const _FakeCardScanRepository(this._handler);

  final Future<CardDetails> Function(String imagePath) _handler;

  @override
  Future<CardDetails> scanCard(String imagePath) => _handler(imagePath);
}
