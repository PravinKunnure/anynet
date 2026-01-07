import 'request_cache.dart';

class MemoryCache implements RequestCache {
  final _cache = <String, dynamic>{};

  @override
  Future<void> save(String key, data) async {
    _cache[key] = data;
  }

  @override
  Future<dynamic> read(String key) async {
    return _cache[key];
  }

  @override
  Future<void> clear() async {
    _cache.clear();
  }
}
