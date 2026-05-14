# Smart OCR Scanner

A Flutter OCR assignment app that scans payment cards and bank passbook documents offline. The app uses Google ML Kit text recognition to read text from an image, then applies local Dart parsers to extract the important fields.

## What This App Does

The project has two scanner flows:

- **Card scanner**: extracts card number, expiry date, and card holder name.
- **Passbook scanner**: extracts account holder name, account number, and IFSC code.

For the passbook flow, the user can capture a bank document with the camera or upload an image from the gallery. After scanning, the app displays the document preview, the extracted bank details, and an expandable raw OCR text section for debugging.

## Tested Working Screenshot

The passbook scanner has been tested successfully. In this tested result, the app extracted:

- Account holder: `GUNA KANTA BORA`
- Account number: `0000000086013121`
- IFSC code: `SBIN0009144`

![Tested passbook scanner result](docs/passbook-scanner-tested.png)

## How The Passbook Scanner Works

1. The user opens the **Passbook scanner** screen.
2. The user either captures an image with the camera or selects one from the gallery.
3. `PassbookScannerBloc` receives the image path and starts the scan.
4. `ScanPassbookUseCase` sends the image to the passbook scan repository.
5. `OcrRepositoryImpl` prepares the image and runs OCR through Google ML Kit.
6. `PassbookParser` reads the raw OCR text and extracts:
   - IFSC code using the Indian IFSC format.
   - Account number using number-pattern candidates and scoring.
   - Account holder name using labelled text and probable-name matching.
7. The result is validated through `BankDetails`.
8. If the scan is valid, the UI shows the extracted details and raw OCR text.

## Main Files

- `lib/main.dart` - app entry point.
- `lib/core/di/service_locator.dart` - dependency setup using `get_it`.
- `lib/features/shared_ocr/data/datasources/text_recognition_datasource.dart` - Google ML Kit OCR integration.
- `lib/features/passbook_scanner/presentation/pages/passbook_scanner_page.dart` - passbook scanner UI.
- `lib/features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart` - passbook scan state management.
- `lib/features/passbook_scanner/domain/parsers/passbook_parser.dart` - bank detail extraction logic.
- `lib/features/passbook_scanner/domain/entities/bank_details.dart` - extracted bank detail model and validation.
- `test/features/passbook_scanner/domain/parsers/passbook_parser_test.dart` - parser tests.

## Tech Stack

- Flutter
- Dart
- `flutter_bloc`
- `get_it`
- `google_mlkit_text_recognition`
- `image_picker`
- `camera`

## Run The App

```bash
flutter pub get
flutter run
```

## Run Tests

```bash
flutter test
```

## Notes

- OCR runs locally through ML Kit text recognition.
- The parser works best when the passbook image clearly shows the account holder name, account number, and IFSC code.
- The raw OCR text view is included to verify what text ML Kit detected from the image.
