import '../entities/bank_details.dart';
import '../repositories/passbook_scan_repository.dart';

class ScanPassbookUseCase {
  const ScanPassbookUseCase(this._repository);

  final PassbookScanRepository _repository;

  Future<BankDetails> call(String imagePath) =>
      _repository.scanPassbook(imagePath);
}
