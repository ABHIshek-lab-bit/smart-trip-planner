import 'package:smart_trip_planner/core/services/api_service.dart';
import 'package:smart_trip_planner/features/expenses/models/expense.dart';

class ExpenseRepository {
  final ApiService _apiService;

  ExpenseRepository(this._apiService);

  Future<List<Expense>> getExpenses(int tripId) async {
    try {
      final response = await _apiService.client.get(
        'expenses/',
        queryParameters: {'trip': tripId},
      );
      return (response.data as List)
          .map((json) => Expense.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch expenses: $e');
    }
  }

  Future<Expense> addExpense(Map<String, dynamic> expenseData) async {
    try {
      final response = await _apiService.client.post(
        'expenses/',
        data: expenseData,
      );
      return Expense.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  Future<void> deleteExpense(int expenseId) async {
    try {
      await _apiService.client.delete('expenses/$expenseId/');
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }
}
