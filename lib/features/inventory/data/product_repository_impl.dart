import '../../../shared/network/app_exception.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import '../domain/product_repository.dart';
import 'dtos/create_product_request_dto.dart';
import 'dtos/patch_product_request_dto.dart';
import 'dtos/product_action_response_dto.dart';
import 'dtos/product_dto.dart';
import 'dtos/products_response_dto.dart';
import 'rest/constants.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._api);

  final HttpDataSource _api;

  @override
  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _api.get<ProductsResponseDto>(
        pathProducts,
        deserializer: ProductsResponseDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<Product> createProduct({
    required String name,
    required String category,
    required DateTime expiryDate,
    required double price,
    double quantity = 1,
    String quantityUnit = 'pcs',
    double? amountPerUnit,
    String? amountPerUnitUnit,
    String? unitLabel,
  }) async {
    try {
      final response = await _api.post<ProductDto>(
        pathProducts,
        body: CreateProductRequestDto(
          name: name.trim(),
          category: normalizeProductCategoryId(category),
          expiryDate: expiryDate,
          price: price,
          quantity: quantity,
          quantityUnit: quantityUnit,
          amountPerUnit: amountPerUnit,
          amountPerUnitUnit: amountPerUnitUnit,
          unitLabel: unitLabel,
        ),
        deserializer: ProductDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<Product> updateProduct({
    required String productId,
    String? name,
    String? category,
    DateTime? expiryDate,
    double? price,
    double? quantity,
    String? quantityUnit,
    double? amountPerUnit,
    String? amountPerUnitUnit,
    String? unitLabel,
    bool? isOpened,
  }) async {
    try {
      final response = await _api.patch<ProductDto>(
        pathProduct(productId),
        body: PatchProductRequestDto(
          name: name?.trim(),
          category: category != null
              ? normalizeProductCategoryId(category)
              : null,
          expiryDate: expiryDate,
          price: price,
          quantity: quantity,
          quantityUnit: quantityUnit,
          amountPerUnit: amountPerUnit,
          amountPerUnitUnit: amountPerUnitUnit,
          unitLabel: unitLabel,
          isOpened: isOpened,
        ),
        deserializer: ProductDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<({Product? product, bool deleted})> consumeProduct(
    String productId,
  ) async {
    try {
      final response = await _api.post<ProductActionResponseDto>(
        '${pathProduct(productId)}/consume',
        deserializer: ProductActionResponseDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> disposeProduct(String productId) async {
    try {
      await _api.post<ProductActionResponseDto>(
        '${pathProduct(productId)}/dispose',
        deserializer: ProductActionResponseDto.fromJson,
      );
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      await _api.delete<void>(pathProduct(productId));
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
