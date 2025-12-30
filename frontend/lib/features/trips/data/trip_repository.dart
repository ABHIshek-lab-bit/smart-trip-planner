import 'package:smart_trip_planner/core/services/api_service.dart';
import 'package:smart_trip_planner/features/trips/models/trip.dart';
import 'package:hive_flutter/hive_flutter.dart';

class TripRepository {
  final ApiService _apiService;
  static const String _boxName = 'tripsBox';

  TripRepository(this._apiService);

  Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  Future<List<Trip>> getTrips() async {
    final box = await Hive.openBox(_boxName);
    try {
      final response = await _apiService.client.get('trips/');
      final List<dynamic> data = response.data;
      final trips = data.map((json) => Trip.fromJson(json)).toList();

      // Cache trips
      await box.put('all_trips', trips.map((e) => e.toJson()).toList());

      return trips;
    } catch (e) {
      // Return cached trips if available
      if (box.containsKey('all_trips')) {
        final List<dynamic> cached = box.get('all_trips');
        return cached
            .map((json) => Trip.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
      throw Exception('Failed to load trips and no cache available: $e');
    }
  }

  Future<void> createTrip(Trip trip) async {
    try {
      await _apiService.client.post('trips/', data: trip.toJson());
    } catch (e) {
      throw Exception('Failed to create trip: $e');
    }
  }

  Future<void> deleteTrip(int tripId) async {
    try {
      await _apiService.client.delete('trips/$tripId/');
    } catch (e) {
      throw Exception('Failed to delete trip: $e');
    }
  }

  Future<Trip> getTrip(int tripId) async {
    try {
      final response = await _apiService.client.get('trips/$tripId/');
      return Trip.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load trip: $e');
    }
  }
}
