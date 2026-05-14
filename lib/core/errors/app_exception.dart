class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message: $cause';
}

class ScanValidationException extends AppException {
  const ScanValidationException(super.message);
}

class OcrException extends AppException {
  const OcrException(super.message, {super.cause});
}
