import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../shared/expiry/expiry_date_parser.dart';
import '../../scan/domain/scan_repository.dart';

enum ExpiryScanSource { ocr, ai }

class ExpiryScanResult {
  const ExpiryScanResult({
    required this.date,
    required this.confidence,
    required this.source,
  });

  final DateTime date;
  final double confidence;
  final ExpiryScanSource source;
}

class ExpiryScanService {
  ExpiryScanService(this._scanRepository);

  final ScanRepository _scanRepository;

  Future<ExpiryScanResult?> scanFromImagePath({
    required String imagePath,
    required String locale,
    required String currency,
  }) async {
    final ocrResult = await _scanWithOcr(imagePath, locale);
    if (ocrResult != null &&
        ocrResult.confidence >= kExpiryOcrConfidenceThreshold) {
      return ocrResult;
    }

    final bytes = await File(imagePath).readAsBytes();
    final aiResult = await _scanRepository.recognizeExpiryDate(
      imageBytes: bytes,
      mimeType: _mimeTypeForPath(imagePath),
      locale: locale,
    );
    if (aiResult == null) return ocrResult;

    if (ocrResult != null &&
        ocrResult.confidence > aiResult.confidence &&
        ocrResult.confidence >= kExpiryOcrConfidenceThreshold) {
      return ocrResult;
    }

    return ExpiryScanResult(
      date: aiResult.date,
      confidence: aiResult.confidence,
      source: ExpiryScanSource.ai,
    );
  }

  Future<ExpiryScanResult?> _scanWithOcr(
    String imagePath,
    String locale,
  ) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      final parsed = parseExpiryFromText(
        recognized.text,
        preferDayFirst: preferDayFirstExpiryLocale(locale),
      );
      if (parsed == null) return null;
      return ExpiryScanResult(
        date: parsed.date,
        confidence: parsed.confidence,
        source: ExpiryScanSource.ocr,
      );
    } catch (_) {
      return null;
    } finally {
      await recognizer.close();
    }
  }

  String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}
