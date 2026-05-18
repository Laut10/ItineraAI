import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/activities_provider.dart';
import '../../trips/providers/trips_provider.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_text_field.dart';
import '../../../common/theme/app_colors.dart';

const _categories = ['FOOD', 'ATTRACTION', 'TRANSPORT', 'ACCOMMODATION', 'ENTERTAINMENT', 'OTHER'];

class CreateActivityScreen extends ConsumerStatefulWidget {
  final String tripId;
  const CreateActivityScreen({super.key, required this.tripId});

  @override
  ConsumerState<CreateActivityScreen> createState() => _CreateActivityScreenState();
}

class _CreateActivityScreenState extends ConsumerState<CreateActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = 'OTHER';
  DateTime? _startTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(DateTime tripStart, DateTime tripEnd) async {
    final initial = _startTime != null &&
            !_startTime!.isBefore(tripStart) &&
            !_startTime!.isAfter(tripEnd)
        ? _startTime!
        : tripStart;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: tripStart,
      lastDate: tripEnd,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;
    setState(() {
      _startTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(activitiesProvider(widget.tripId).notifier).createActivity(
        widget.tripId,
        {
          'title': _titleController.text.trim(),
          'location': _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          'description': _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          'category': _category,
          'startTime': _startTime?.toIso8601String(),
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
    final tripStart = tripAsync.valueOrNull?.startDate;
    final tripEnd = tripAsync.valueOrNull?.endDate;

    return Scaffold(
      appBar: AppBar(title: const Text('New Activity')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Activity name',
                hint: 'e.g. Visit Senso-ji Temple',
                controller: _titleController,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Location (optional)',
                hint: 'e.g. Asakusa, Tokyo',
                controller: _locationController,
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 16),
              Text(
                'Category',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories
                    .map(
                      (cat) => ChoiceChip(
                        label: Text(cat),
                        selected: _category == cat,
                        onSelected: (_) => setState(() => _category = cat),
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        labelStyle: TextStyle(
                          color: _category == cat
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: _category == cat
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Start time (optional)',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: tripStart != null && tripEnd != null
                    ? () => _pickTime(tripStart, tripEnd)
                    : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        _startTime != null
                            ? '${_startTime!.day}/${_startTime!.month} at ${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}'
                            : 'Select time',
                        style: TextStyle(
                          color: _startTime != null
                              ? AppColors.textPrimary
                              : AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Notes (optional)',
                hint: 'Tips, things to know...',
                controller: _descriptionController,
                maxLines: 3,
              ),
              const SizedBox(height: 40),
              AppButton(
                label: 'Add Activity',
                onPressed: _submit,
                isLoading: _isLoading,
                icon: Icons.add,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
