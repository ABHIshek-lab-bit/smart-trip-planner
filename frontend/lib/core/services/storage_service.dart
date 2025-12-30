import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String _authBoxName = 'authBox';
  static const String _tokenKey = 'token';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_authBoxName);
  }

  Future<void> saveToken(String token) async {
    final box = Hive.box(_authBoxName);
    await box.put(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final box = Hive.box(_authBoxName);
    return box.get(_tokenKey);
  }

  Future<void> clearToken() async {
    final box = Hive.box(_authBoxName);
    await box.delete(_tokenKey);
  }
}
