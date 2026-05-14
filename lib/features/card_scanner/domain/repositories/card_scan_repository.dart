import '../entities/card_details.dart';

abstract class CardScanRepository {
  Future<CardDetails> scanCard(String imagePath);
}
