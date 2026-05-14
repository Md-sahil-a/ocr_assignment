import 'package:image_picker/image_picker.dart';

abstract class ImageCaptureService {
  Future<String?> pickFromGallery();
}

class ImagePickerCaptureService implements ImageCaptureService {
  ImagePickerCaptureService(this._picker);

  final ImagePicker _picker;

  @override
  Future<String?> pickFromGallery() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 92,
      maxWidth: 2200,
    );
    return image?.path;
  }
}
