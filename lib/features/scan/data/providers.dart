import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/providers/private_api_provider.dart';
import '../domain/scan_repository.dart';
import 'scan_repository_impl.dart';

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepositoryImpl(ref.watch(privateApiProvider));
});
