import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/expenses_provider.dart';
import '../../trips/providers/trips_provider.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_text_field.dart';
import '../../../common/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';

class CreateExpenseScreen extends ConsumerStatefulWidget {
  final String tripId;
  const CreateExpenseScreen({super.key, required this.tripId});

  @override
  ConsumerState<CreateExpenseScreen> createState() =>
      _CreateExpenseScreenState();
}

class _CreateExpenseScreenState extends ConsumerState<CreateExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _currency = 'USD';
  bool _isLoading = false;
  Set<String> _selectedParticipants = {};

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedParticipants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one participant')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0;
    final sharePerPerson = amount / _selectedParticipants.length;

    setState(() => _isLoading = true);
    try {
      await ref.read(expensesProvider(widget.tripId).notifier).createExpense(
        widget.tripId,
        {
          'title': _titleController.text.trim(),
          'amount': amount,
          'currency': _currency,
          'participants': _selectedParticipants
              .map((userId) => {'userId': userId, 'share': sharePerPerson})
              .toList(),
        },
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(tripDetailProvider(widget.tripId));
    final currentUser = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('New Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Description',
                hint: 'e.g. Dinner at restaurant',
                controller: _titleController,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a description' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Amount',
                      hint: '0.00',
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter amount';
                        if (double.tryParse(v) == null) return 'Invalid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 90,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Currency',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _currency,
                          items: ['USD', 'EUR', 'GBP', 'JPY', 'ARS']
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _currency = v!),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Split between',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              tripAsync.when(
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const Text('Error loading members'),
                data: (trip) => Column(
                  children: trip.members.map((m) {
                    final isSelected = _selectedParticipants.contains(m.userId);
                    return CheckboxListTile(
                      value: isSelected,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedParticipants.add(m.userId);
                          } else {
                            _selectedParticipants.remove(m.userId);
                          }
                        });
                      },
                      title: Text(
                        m.user.name +
                            (m.userId == currentUser?.id ? ' (you)' : ''),
                      ),
                      activeColor: AppColors.primary,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 40),
              AppButton(
                label: 'Add Expense',
                onPressed: _submit,
                isLoading: _isLoading,
                icon: Icons.receipt_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
