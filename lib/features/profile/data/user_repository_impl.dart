import '../../auth/data/dtos/user_dto.dart';
import '../../auth/data/rest/constants.dart';
import '../../auth/domain/auth_user.dart';
import '../../../shared/network/app_exception.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../domain/user_repository.dart';
import 'dtos/patch_user_request_dto.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._api);

  final HttpDataSource _api;

  @override
  Future<AuthUser> fetchUser() async {
    try {
      final response = await _api.get<UserDto>(
        pathUser,
        deserializer: UserDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<AuthUser> updateCurrency(String currencyCode) async {
    try {
      final response = await _api.patch<UserDto>(
        pathUser,
        body: PatchUserRequestDto(currency: currencyCode),
        deserializer: UserDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
