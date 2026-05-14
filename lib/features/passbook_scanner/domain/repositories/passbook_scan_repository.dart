import '../entities/bank_details.dart';

abstract class PassbookScanRepository {
  Future<BankDetails> scanPassbook(String imagePath);
}
