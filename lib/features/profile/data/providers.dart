import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/network.dart';
import '../domain/allergens_repository.dart';
import '../domain/user_repository.dart';
import 'allergens_repository_impl.dart';
import 'user_repository_impl.dart';

final allergensRepositoryProvider = Provider<AllergensRepository>((ref) {
  final repository = AllergensRepositoryImpl(
    ref.watch(privateApiProvider),
    HttpCancelToken(),
  );
  ref.onDispose(() => repository.dispose());
  return repository;
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(ref.watch(privateApiProvider));
});
