import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/card_details.dart';
import '../../domain/usecases/scan_card_usecase.dart';

part 'card_scanner_event.dart';
part 'card_scanner_state.dart';

class CardScannerBloc extends Bloc<CardScannerEvent, CardScannerState> {
  CardScannerBloc(this._scanCardUseCase) : super(const CardScannerInitial()) {
    on<CardScanRequested>(_onScanRequested);
    on<CardScanResetRequested>((_, emit) => emit(const CardScannerInitial()));
  }

  final ScanCardUseCase _scanCardUseCase;
  String? _temporaryImagePath;

  Future<void> _onScanRequested(
    CardScanRequested event,
    Emitter<CardScannerState> emit,
  ) async {
    emit(const CardScannerLoading());
    try {
      final details = await _scanCardUseCase(event.imagePath);
      final validationMessage = details.validationMessage;
      if (validationMessage != null) {
        if (event.isTemporaryImage) {
          await _deleteTemporaryImage(event.imagePath);
        }
        emit(CardScannerFailure(validationMessage));
        return;
      }
      if (event.isTemporaryImage) {
        final previousPath = _temporaryImagePath;
        if (previousPath != null && previousPath != event.imagePath) {
          await _deleteTemporaryImage(previousPath);
        }
        _temporaryImagePath = event.imagePath;
      }
      emit(
        CardScannerSuccess(
          imagePath: event.imagePath,
          details: details,
          isTemporaryImage: event.isTemporaryImage,
        ),
      );
    } on AppException catch (error) {
      if (event.isTemporaryImage) {
        await _deleteTemporaryImage(event.imagePath);
      }
      emit(CardScannerFailure(error.message));
    } catch (_) {
      if (event.isTemporaryImage) {
        await _deleteTemporaryImage(event.imagePath);
      }
      emit(
        const CardScannerFailure(
          'Unable to scan this card. Please retry with a sharper image.',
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
