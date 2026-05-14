import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/image_capture_service.dart';
import '../../domain/entities/bank_details.dart';
import '../../domain/usecases/scan_passbook_usecase.dart';

part 'passbook_scanner_event.dart';
part 'passbook_scanner_state.dart';

class PassbookScannerBloc
    extends Bloc<PassbookScannerEvent, PassbookScannerState> {
  PassbookScannerBloc(this._captureService, this._scanPassbookUseCase)
    : super(const PassbookScannerInitial()) {
    on<PassbookScanRequested>(_onScanRequested);
    on<PassbookGalleryScanRequested>(_onGalleryScanRequested);
    on<PassbookScanResetRequested>(
      (_, emit) => emit(const PassbookScannerInitial()),
    );
  }

  final ImageCaptureService _captureService;
  final ScanPassbookUseCase _scanPassbookUseCase;
  String? _temporaryImagePath;

  Future<void> _onScanRequested(
    PassbookScanRequested event,
    Emitter<PassbookScannerState> emit,
  ) async {
    await _scanPath(
      event.imagePath,
      emit,
      isTemporaryImage: event.isTemporaryImage,
    );
  }

  Future<void> _onGalleryScanRequested(
    PassbookGalleryScanRequested event,
    Emitter<PassbookScannerState> emit,
  ) async {
    emit(const PassbookScannerLoading());
    try {
      final imagePath = await _captureService.pickFromGallery();
      if (imagePath == null) {
        emit(const PassbookScannerInitial());
        return;
      }

      await _scanPath(
        imagePath,
        emit,
        emitLoading: false,
        isTemporaryImage: false,
      );
    } on AppException catch (error) {
      emit(PassbookScannerFailure(error.message));
    } catch (_) {
      emit(
        const PassbookScannerFailure(
          'Unable to select this image. Please try another file.',
        ),
      );
    }
  }

  Future<void> _scanPath(
    String imagePath,
    Emitter<PassbookScannerState> emit, {
    bool emitLoading = true,
    required bool isTemporaryImage,
  }) async {
    if (emitLoading) emit(const PassbookScannerLoading());
    try {
      final details = await _scanPassbookUseCase(imagePath);
      final validationMessage = details.validationMessage;
      if (validationMessage != null) {
        if (isTemporaryImage) {
          await _deleteTemporaryImage(imagePath);
        }
        emit(PassbookScannerFailure(validationMessage));
        return;
      }
      if (isTemporaryImage) {
        final previousPath = _temporaryImagePath;
        if (previousPath != null && previousPath != imagePath) {
          await _deleteTemporaryImage(previousPath);
        }
        _temporaryImagePath = imagePath;
      }
      emit(
        PassbookScannerSuccess(
          imagePath: imagePath,
          details: details,
          isTemporaryImage: isTemporaryImage,
        ),
      );
    } on AppException catch (error) {
      if (isTemporaryImage) {
        await _deleteTemporaryImage(imagePath);
      }
      emit(PassbookScannerFailure(error.message));
    } catch (_) {
      if (isTemporaryImage) {
        await _deleteTemporaryImage(imagePath);
      }
      emit(
        const PassbookScannerFailure(
          'Unable to scan this document. Please retry with a sharper image.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    final path = _temporaryImagePath;
    if (path != null) {
      await _deleteTemporaryImage(path);
    }
    return super.close();
  }

  Future<void> _deleteTemporaryImage(String path) async {
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
