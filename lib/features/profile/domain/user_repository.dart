import '../../auth/domain/auth_user.dart';

abstract class UserRepository {
  Future<AuthUser> fetchUser();

  Future<AuthUser> updateCurrency(String currencyCode);
}
