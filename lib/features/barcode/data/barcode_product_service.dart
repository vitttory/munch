import 'package:dio/dio.dart';

import 'barcode_product.dart';

const _baseUrl = 'https://world.openfoodfacts.org';

/// Fetches product info by barcode from Open Food Facts API.
class BarcodeProductService {
  BarcodeProductService._();

  static final _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  static Future<BarcodeProduct?> fetchByBarcode(String barcode) async {
    try {
      final response = await _dio.get('/api/v0/product/$barcode.json');
      final data = response.data as Map<String, dynamic>?;
      if (data == null || (data['status'] != 1 && data['status'] != 'found')) {
        return null;
      }
      return BarcodeProduct.fromJson(data);
    } catch (_) {
      return null;
    }
  }
}
