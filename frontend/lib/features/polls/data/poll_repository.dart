import 'package:smart_trip_planner/core/services/api_service.dart';
import 'package:smart_trip_planner/features/polls/models/poll.dart';

class PollRepository {
  final ApiService _apiService;

  PollRepository(this._apiService);

  Future<List<Poll>> getPolls(int tripId) async {
    try {
      final response = await _apiService.client.get(
        'polls/',
        queryParameters: {'trip': tripId},
      );
      return (response.data as List)
          .map((json) => Poll.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch polls: $e');
    }
  }

  Future<Poll> createPoll(Map<String, dynamic> pollData) async {
    try {
      final response = await _apiService.client.post(
        'polls/',
        data: pollData,
      );
      return Poll.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create poll: $e');
    }
  }

  Future<void> deletePoll(int pollId) async {
    try {
      await _apiService.client.delete('polls/$pollId/');
    } catch (e) {
      throw Exception('Failed to delete poll: $e');
    }
  }

  Future<void> votePoll(int pollId, int optionId) async {
    try {
      await _apiService.client.post(
        'polls/$pollId/vote/',
        data: {'option_id': optionId},
      );
    } catch (e) {
      throw Exception('Failed to vote: $e');
    }
  }
}
