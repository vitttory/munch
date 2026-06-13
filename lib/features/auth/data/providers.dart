import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../shared/network/providers/private_api_provider.dart';
import '../../../shared/network/providers/public_api_provider.dart';
import '../../../shared/storage/secure_storage_repository.dart';
import '../domain/auth_repository.dart';
import 'auth_repository_impl.dart';
import 'auth_token_storage_impl.dart';
import 'google_sign_in_service_impl.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(publicApiProvider),
    ref.watch(privateApiProvider),
    GoogleSignInServiceImpl(GoogleSignIn.instance),
    AuthTokenStorageImpl(
      SecureStorageRepository(const FlutterSecureStorage()),
    ),
  ),
);
