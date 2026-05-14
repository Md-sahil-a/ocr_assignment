import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract class ImagePreprocessor {
  Future<String> process(String imagePath);
}

class LightweightImagePreprocessor implements ImagePreprocessor {
  const LightweightImagePreprocessor({
    this.maxDimension = 1800,
    this.contrast = 115,
  });

  final int maxDimension;
  final int contrast;

  @override
  Future<String> process(String imagePath) async {
    final sourceFile = File(imagePath);
    final bytes = await sourceFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return imagePath;

    var image = img.bakeOrientation(decoded);
    image = _resizeIfNeeded(image);
    image = img.grayscale(image);
    image = img.adjustColor(image, contrast: contrast / 100);
    image = img.convolution(
      image,
      filter: const [0, -1, 0, -1, 5, -1, 0, -1, 0],
      div: 1,
    );

    final directory = await getTemporaryDirectory();
    final outputPath = p.join(
      directory.path,
      'ocr_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await File(outputPath).writeAsBytes(img.encodeJpg(image, quality: 92));
    return outputPath;
  }

  img.Image _resizeIfNeeded(img.Image image) {
    final longestSide = math.max(image.width, image.height);
    if (longestSide <= maxDimension) return image;
    if (image.width >= image.height) {
      return img.copyResize(image, width: maxDimension);
    }
    return img.copyResize(image, height: maxDimension);
  }
}
