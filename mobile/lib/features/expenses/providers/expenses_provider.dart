import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/expense.dart';

final expensesProvider =
    AsyncNotifierProviderFamily<ExpensesNotifier, List<Expense>, String>(
        ExpensesNotifier.new);

class ExpensesNotifier extends FamilyAsyncNotifier<List<Expense>, String> {
  @override
  Future<List<Expense>> build(String tripId) => _fetch(tripId);

  Future<List<Expense>> _fetch(String tripId) async {
    final data =
        await DioClient.instance.get<List<dynamic>>(ApiConstants.expenses(tripId));
    return data.map((e) => Expense.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createExpense(String tripId, Map<String, dynamic> body) async {
    final data = await DioClient.instance.post<Map<String, dynamic>>(
      ApiConstants.expenses(tripId),
      data: body,
    );
    final expense = Expense.fromJson(data);
    state = AsyncData([expense, ...state.valueOrNull ?? []]);
  }

  Future<void> deleteExpense(String tripId, String expenseId) async {
    await DioClient.instance.delete('${ApiConstants.expenses(tripId)}/$expenseId');
    state = AsyncData(
      state.valueOrNull?.where((e) => e.id != expenseId).toList() ?? [],
    );
  }

  Future<void> refresh(String tripId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(tripId));
  }
}

final expenseSummaryProvider =
    FutureProviderFamily<ExpenseSummary, String>((ref, tripId) async {
  final data = await DioClient.instance
      .get<Map<String, dynamic>>(ApiConstants.expenseSummary(tripId));
  return ExpenseSummary.fromJson(data);
});
