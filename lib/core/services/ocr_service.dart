import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../models/discharge_form.dart';

class OcrService {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Reads the original, a high-contrast copy, and a thresholded copy.
  /// Thresholding is particularly effective for engraved metal nameplates.
  Future<OcrResult> extractText(File imageFile) async {
    final inputs = <File>[imageFile];
    inputs.addAll(await _createPreprocessedCopies(imageFile));

    final texts = <String>[];
    final blocks = <TextBlock>[];
    var totalConfidence = 0.0;
    var confidenceCount = 0;

    for (final input in inputs) {
      final recognized = await _recognizer.processImage(
        InputImage.fromFile(input),
      );
      if (recognized.text.trim().isNotEmpty) texts.add(recognized.text);
      for (final block in recognized.blocks) {
        final values = block.lines
            .expand((line) => line.elements)
            .map((element) => element.confidence ?? 0.0)
            .toList();
        final confidence = values.isEmpty
            ? 0.0
            : values.reduce((a, b) => a + b) / values.length;
        blocks.add(TextBlock(text: block.text, confidence: confidence));
        totalConfidence += confidence;
        confidenceCount++;
      }
    }

    final rawText = texts.toSet().join('\n');
    final form = DischargeForm.fromOcrText(rawText);
    final confidence = confidenceCount == 0
        ? 0.0
        : totalConfidence / confidenceCount;
    return OcrResult(
      rawText: rawText,
      blocks: blocks,
      confidence: confidence,
      needsReview: confidence < 0.72 || !form.hasRequiredFields,
      detectedFields: {
        'brand': form.brand.isNotEmpty,
        'modelNumber': form.modelNumber.isNotEmpty,
        'serialNumber': form.serialNumber.isNotEmpty,
        'voltage': form.voltage.isNotEmpty,
      },
    );
  }

  Future<List<File>> _createPreprocessedCopies(File source) async {
    try {
      final decoded = img.decodeImage(await source.readAsBytes());
      if (decoded == null) return const [];
      var image = img.bakeOrientation(decoded);
      if (image.width < 1800) {
        image = img.copyResize(
          image,
          width: 1800,
          interpolation: img.Interpolation.cubic,
        );
      }
      image = img.adjustColor(
        img.grayscale(image),
        contrast: 1.55,
        brightness: 1.05,
      );
      final directory = await getTemporaryDirectory();
      final enhancedFile = File(
        '${directory.path}/ocr_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await enhancedFile.writeAsBytes(
        img.encodeJpg(image, quality: 95),
        flush: true,
      );

      // This is the Flutter equivalent of the thresholding pass in the Python
      // example: it separates dark stamped text from a bright metal plate.
      final thresholded = img.luminanceThreshold(
        image.clone(),
        threshold: 0.62,
      );
      final thresholdedFile = File(
        '${directory.path}/ocr_threshold_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await thresholdedFile.writeAsBytes(
        img.encodeJpg(thresholded, quality: 100),
        flush: true,
      );
      return [enhancedFile, thresholdedFile];
    } catch (_) {
      return const [];
    }
  }

  Future<void> dispose() => _recognizer.close();
}

class OcrResult {
  final String rawText;
  final List<TextBlock> blocks;
  final double confidence;
  final bool needsReview;
  final Map<String, bool> detectedFields;

  OcrResult({
    required this.rawText,
    required this.blocks,
    required this.confidence,
    required this.needsReview,
    this.detectedFields = const {},
  });
}

class TextBlock {
  final String text;
  final double confidence;
  TextBlock({required this.text, required this.confidence});
}
