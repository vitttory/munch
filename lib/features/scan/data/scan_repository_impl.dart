import 'dart:convert';

import '../../../shared/network/app_exception.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../../inventory/data/dtos/create_product_request_dto.dart';
import '../../inventory/data/dtos/products_response_dto.dart';
import '../domain/recognized_product.dart';
import '../domain/scan_repository.dart';
import 'dtos/bulk_create_products_request_dto.dart';
import 'dtos/recognize_products_request_dto.dart';
import 'dtos/recognize_products_response_dto.dart';
import 'dtos/recognized_product_dto.dart';
import 'rest/constants.dart';

class ScanRepositoryImpl implements ScanRepository {
  ScanRepositoryImpl(this._api);

  final HttpDataSource _api;

  @override
  Future<List<RecognizedProduct>> recognizeProducts({
    required List<int> imageBytes,
    required String mimeType,
    required ScanMode mode,
    required String locale,
    required String currency,
  }) async {
    try {
      final response = await _api.post<RecognizeProductsResponseDto>(
        pathProductsRecognize,
        body: RecognizeProductsRequestDto(
          imageBase64: base64Encode(imageBytes),
          imageMimeType: mimeType,
          mode: mode.name,
          locale: locale,
          currency: currency,
        ),
        deserializer: RecognizeProductsResponseDto.fromJson,
        timeout: const Duration(seconds: 90),
      );
      return response.items.map((dto) => dto.toDomain()).toList();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<({DateTime date, double confidence})?> recognizeExpiryDate({
    required List<int> imageBytes,
    required String mimeType,
    required String locale,
  }) async {
    try {
      final response = await _api.post<RecognizeProductsResponseDto>(
        pathProductsRecognize,
        body: RecognizeProductsRequestDto(
          imageBase64: base64Encode(imageBytes),
          imageMimeType: mimeType,
          mode: 'expiry',
          locale: locale,
          currency: 'USD',
        ),
        deserializer: RecognizeProductsResponseDto.fromJson,
        timeout: const Duration(seconds: 60),
      );
      for (final item in response.items) {
        if (item.expiryDate != null) {
          return (date: item.expiryDate!, confidence: item.confidence);
        }
      }
      return null;
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<int> addProductsToStorage(List<ScanReviewItem> items) async {
    final selected = items.where((item) => item.selected).toList();
    if (selected.isEmpty) return 0;

    try {
      final response = await _api.post<ProductsResponseDto>(
        pathProductsBulk,
        body: BulkCreateProductsRequestDto(
          products: selected
              .map(
                (item) => CreateProductRequestDto(
                  name: item.name.trim(),
                  category: item.category,
                  expiryDate: item.expiryDate,
                  price: item.price,
                  quantity: item.quantity,
                ),
              )
              .toList(),
        ),
        deserializer: ProductsResponseDto.fromJson,
      );
      return response.products.length;
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
