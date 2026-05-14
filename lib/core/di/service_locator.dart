import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

import '../../features/card_scanner/data/repositories/card_scan_repository_impl.dart';
import '../../features/card_scanner/domain/parsers/card_parser.dart';
import '../../features/card_scanner/domain/repositories/card_scan_repository.dart';
import '../../features/card_scanner/domain/usecases/scan_card_usecase.dart';
import '../../features/card_scanner/presentation/bloc/card_scanner_bloc.dart';
import '../../features/passbook_scanner/data/repositories/passbook_scan_repository_impl.dart';
import '../../features/passbook_scanner/domain/parsers/passbook_parser.dart';
import '../../features/passbook_scanner/domain/repositories/passbook_scan_repository.dart';
import '../../features/passbook_scanner/domain/usecases/scan_passbook_usecase.dart';
import '../../features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart';
import '../../features/shared_ocr/data/datasources/text_recognition_datasource.dart';
import '../../features/shared_ocr/data/repositories/ocr_repository_impl.dart';
import '../../features/shared_ocr/domain/repositories/ocr_repository.dart';
import '../../features/shared_ocr/domain/services/ocr_service.dart';
import '../services/image_capture_service.dart';
import '../services/image_preprocessor.dart';
import '../services/scan_quality_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt
    ..registerLazySingleton<ImagePicker>(ImagePicker.new)
    ..registerLazySingleton<ImageCaptureService>(
      () => ImagePickerCaptureService(getIt<ImagePicker>()),
    )
    ..registerLazySingleton<ImagePreprocessor>(LightweightImagePreprocessor.new)
    ..registerLazySingleton<ScanQualityService>(
      LightweightScanQualityService.new,
    )
    ..registerLazySingleton<OcrService>(
      TextRecognitionDatasource.new,
      dispose: (service) {
        if (service is TextRecognitionDatasource) {
          return service.dispose();
        }
      },
    )
    ..registerLazySingleton<OcrRepository>(
      () => OcrRepositoryImpl(
        getIt<OcrService>(),
        getIt<ImagePreprocessor>(),
        getIt<ScanQualityService>(),
      ),
    )
    ..registerLazySingleton<CardParser>(CardParser.new)
    ..registerLazySingleton<PassbookParser>(PassbookParser.new)
    ..registerLazySingleton<CardScanRepository>(
      () => CardScanRepositoryImpl(getIt<OcrRepository>(), getIt<CardParser>()),
    )
    ..registerLazySingleton<PassbookScanRepository>(
      () => PassbookScanRepositoryImpl(
        getIt<OcrRepository>(),
        getIt<PassbookParser>(),
      ),
    )
    ..registerLazySingleton<ScanCardUseCase>(
      () => ScanCardUseCase(getIt<CardScanRepository>()),
    )
    ..registerLazySingleton<ScanPassbookUseCase>(
      () => ScanPassbookUseCase(getIt<PassbookScanRepository>()),
    )
    ..registerFactory<CardScannerBloc>(
      () => CardScannerBloc(getIt<ScanCardUseCase>()),
    )
    ..registerFactory<PassbookScannerBloc>(
      () => PassbookScannerBloc(
        getIt<ImageCaptureService>(),
        getIt<ScanPassbookUseCase>(),
      ),
    );
}
