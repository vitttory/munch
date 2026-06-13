import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'missing_element_exception.dart';
import 'object_storage.dart';

/// [ObjectStorage] backed by [FlutterSecureStorage].
class SecureStorageRepository implements ObjectStorage {
  SecureStorageRepository(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> contains(String key) => _storage.containsKey(key: key);

  @override
  Future<T> get<T>(String key) async {
    final string = await _storage.read(key: key);
    if (string == null) {
      throw MissingElementException(key);
    }
    return jsonDecode(string) as T;
  }

  @override
  Future<void> put(String key, Object object) async {
    await _storage.write(key: key, value: jsonEncode(object));
  }

  @override
  Future<void> remove(String key) => _storage.delete(key: key);

  @override
  Future<void> clear() => _storage.deleteAll();
}
