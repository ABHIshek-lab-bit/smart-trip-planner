import 'package:smart_trip_planner/core/services/api_service.dart';

class ChatRepository {
  final ApiService _apiService;

  ChatRepository(this._apiService);

  Future<List<Map<String, dynamic>>> getMessages(int tripId) async {
    try {
      final response = await _apiService.client.get(
        'chat-messages/',
        queryParameters: {'trip': tripId},
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  Future<Map<String, dynamic>> sendMessage(int tripId, String message) async {
    try {
      final response = await _apiService.client.post(
        'chat-messages/',
        data: {
          'trip': tripId,
          'message': message,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
}
