/// Key-value storage for JSON-serializable objects.
abstract class ObjectStorage {
  Future<bool> contains(String key);

  Future<T> get<T>(String key);

  Future<void> put(String key, Object object);

  Future<void> remove(String key);

  Future<void> clear();
}
