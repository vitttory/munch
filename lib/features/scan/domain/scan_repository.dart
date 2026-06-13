import '../domain/recognized_product.dart';

abstract class ScanRepository {
  Future<List<RecognizedProduct>> recognizeProducts({
    required List<int> imageBytes,
    required String mimeType,
    required ScanMode mode,
    required String locale,
    required String currency,
  });

  Future<({DateTime date, double confidence})?> recognizeExpiryDate({
    required List<int> imageBytes,
    required String mimeType,
    required String locale,
  });

  Future<int> addProductsToStorage(List<ScanReviewItem> items);
}
