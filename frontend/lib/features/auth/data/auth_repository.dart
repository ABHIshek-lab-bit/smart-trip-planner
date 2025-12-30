import 'package:smart_trip_planner/core/services/api_service.dart';
import 'package:smart_trip_planner/core/services/storage_service.dart';

class AuthRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthRepository(this._apiService, this._storageService);

  Future<void> login(String email, String password) async {
    try {
      final response = await _apiService.client.post('users/token/', data: {
        'email': email,
        'password': password,
      });
      final token = response.data['access'];
      await _storageService.saveToken(token);
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> register(String username, String email, String password) async {
    try {
      await _apiService.client.post('users/register/', data: {
        'username': username,
        'email': email,
        'password': password,
      });
      // Auto-login after registration
      await login(email, password);
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }
}
