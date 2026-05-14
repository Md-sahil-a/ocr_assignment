import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/core/services/image_capture_service.dart';
import 'package:smart_ocr_scanner/features/passbook_scanner/domain/entities/bank_details.dart';
import 'package:smart_ocr_scanner/features/passbook_scanner/domain/repositories/passbook_scan_repository.dart';
import 'package:smart_ocr_scanner/features/passbook_scanner/domain/usecases/scan_passbook_usecase.dart';
import 'package:smart_ocr_scanner/features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart';

void main() {
  group('PassbookScannerBloc', () {
    blocTest<PassbookScannerBloc, PassbookScannerState>(
      'emits loading and success for a valid camera scan',
      build: () => PassbookScannerBloc(
        const _FakeImageCaptureService(null),
        ScanPassbookUseCase(
          _FakePassbookScanRepository(
            (_) async => const BankDetails(
              accountHolderName: 'RAHUL MEHTA',
              accountNumber: '123456789012',
              ifscCode: 'HDFC0001234',
            ),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const PassbookScanRequested(
          '/tmp/passbook.jpg',
          isTemporaryImage: false,
        ),
      ),
      expect: () => [
        const PassbookScannerLoading(),
        const PassbookScannerSuccess(
          imagePath: '/tmp/passbook.jpg',
          details: BankDetails(
            accountHolderName: 'RAHUL MEHTA',
            accountNumber: '123456789012',
            ifscCode: 'HDFC0001234',
          ),
          isTemporaryImage: false,
        ),
      ],
    );

    blocTest<PassbookScannerBloc, PassbookScannerState>(
      'uses gallery service without exposing plugin source in event',
      build: () => PassbookScannerBloc(
        const _FakeImageCaptureService('/tmp/gallery.jpg'),
        ScanPassbookUseCase(
          _FakePassbookScanRepository(
            (_) async => const BankDetails(
              accountHolderName: 'ANANYA RAO',
              accountNumber: '456789012345',
            ),
          ),
        ),
      ),
      act: (bloc) => bloc.add(const PassbookGalleryScanRequested()),
      expect: () => [
        const PassbookScannerLoading(),
        const PassbookScannerSuccess(
          imagePath: '/tmp/gallery.jpg',
          details: BankDetails(
            accountHolderName: 'ANANYA RAO',
            accountNumber: '456789012345',
          ),
          isTemporaryImage: false,
        ),
      ],
    );

    blocTest<PassbookScannerBloc, PassbookScannerState>(
      'emits failure when holder name is missing',
      build: () => PassbookScannerBloc(
        const _FakeImageCaptureService(null),
        ScanPassbookUseCase(
          _FakePassbookScanRepository(
            (_) async => const BankDetails(accountNumber: '123456789012'),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const PassbookScanRequested(
          '/tmp/passbook.jpg',
          isTemporaryImage: false,
        ),
      ),
      expect: () => [
        const PassbookScannerLoading(),
        isA<PassbookScannerFailure>(),
      ],
    );
  });
}

class _FakeImageCaptureService implements ImageCaptureService {
  const _FakeImageCaptureService(this.path);

  final String? path;

  @override
  Future<String?> pickFromGallery() async => path;
}

class _FakePassbookScanRepository implements PassbookScanRepository {
  const _FakePassbookScanRepository(this._handler);

  final Future<BankDetails> Function(String imagePath) _handler;

  @override
  Future<BankDetails> scanPassbook(String imagePath) => _handler(imagePath);
}
