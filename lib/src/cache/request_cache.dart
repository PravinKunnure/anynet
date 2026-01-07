abstract class RequestCache {
  Future<void> save(String key, dynamic data);
  Future<dynamic> read(String key);
  Future<void> clear();
}
