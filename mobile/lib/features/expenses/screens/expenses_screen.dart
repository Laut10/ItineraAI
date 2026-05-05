import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/expenses_provider.dart';
import '../models/expense.dart';
import '../../../common/widgets/loading_overlay.dart';
import '../../../common/widgets/error_view.dart';
import '../../../common/theme/app_colors.dart';

class ExpensesScreen extends ConsumerWidget {
  final String tripId;
  const ExpensesScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesProvider(tripId));
    final summaryAsync = ref.watch(expenseSummaryProvider(tripId));
    final currencyFmt = NumberFormat.currency(symbol: '\$');

    return expensesAsync.when(
      loading: () => const CenteredLoader(),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(expensesProvider(tripId)),
      ),
      data: (expenses) => Column(
        children: [
          // Summary card
          summaryAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (summary) => Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total spent',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  Text(
                    currencyFmt.format(summary.totalSpent),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (summary.transactions.isNotEmpty) ...[
                    const Divider(color: Colors.white24, height: 24),
                    const Text('To settle:',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    ...summary.transactions.take(2).map(
                          (t) => Text(
                            '${t.from.substring(0, 6)}... owes ${t.to.substring(0, 6)}... ${currencyFmt.format(t.amount)}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ),

          // Expense list
          Expanded(
            child: expenses.isEmpty
                ? _EmptyExpenses(tripId: tripId)
                : RefreshIndicator(
                    onRefresh: () =>
                        ref.read(expensesProvider(tripId).notifier).refresh(tripId),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: expenses.length,
                      itemBuilder: (context, index) =>
                          _ExpenseCard(expense: expenses[index]),
                    ),
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => context.push('/trips/$tripId/expenses/new'),
              icon: const Icon(Icons.add),
              label: const Text('Add expense'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final Expense expense;
  const _ExpenseCard({required this.expense});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceVariant,
          child: Text(
            expense.currency,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(expense.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Paid by ${expense.paidBy.name}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: Text(
          '${expense.currency} ${expense.amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _EmptyExpenses extends StatelessWidget {
  final String tripId;
  const _EmptyExpenses({required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_outlined, size: 56, color: AppColors.textHint),
          const SizedBox(height: 12),
          const Text('No expenses yet'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.push('/trips/$tripId/expenses/new'),
            icon: const Icon(Icons.add),
            label: const Text('Add first expense'),
          ),
        ],
      ),
    );
  }
}
