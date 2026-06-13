import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/network.dart';
import '../../scan/data/providers.dart';
import '../domain/product_repository.dart';
import 'expiry_scan_service.dart';
import 'product_repository_impl.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(ref.watch(privateApiProvider));
});

final expiryScanServiceProvider = Provider<ExpiryScanService>((ref) {
  return ExpiryScanService(ref.watch(scanRepositoryProvider));
});
