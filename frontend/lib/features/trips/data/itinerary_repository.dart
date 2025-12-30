import 'package:smart_trip_planner/core/services/api_service.dart';

class ItineraryRepository {
  final ApiService _apiService;

  ItineraryRepository(this._apiService);

  Future<List<dynamic>> getItinerary(int tripId) async {
    try {
      final response = await _apiService.client
          .get('itinerary/', queryParameters: {'trip': tripId});
      return response.data;
    } catch (e) {
      throw Exception('Failed to fetch itinerary: $e');
    }
  }

  Future<void> addItineraryItem(int tripId, Map<String, dynamic> item) async {
    try {
      item['trip'] = tripId;
      await _apiService.client.post('itinerary/', data: item);
    } catch (e) {
      throw Exception('Failed to add item: $e');
    }
  }

  Future<void> deleteItineraryItem(int itemId) async {
    try {
      await _apiService.client.delete('itinerary/$itemId/');
    } catch (e) {
      throw Exception('Failed to delete item: $e');
    }
  }

  Future<void> updateItineraryItem(
      int itemId, Map<String, dynamic> item) async {
    try {
      await _apiService.client.patch('itinerary/$itemId/', data: item);
    } catch (e) {
      throw Exception('Failed to update item: $e');
    }
  }
}
