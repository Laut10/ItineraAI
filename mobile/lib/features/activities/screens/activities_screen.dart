import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/activities_provider.dart';
import '../models/activity.dart';
import '../../../common/widgets/loading_overlay.dart';
import '../../../common/widgets/error_view.dart';
import '../../../common/theme/app_colors.dart';

class ActivitiesScreen extends ConsumerWidget {
  final String tripId;
  const ActivitiesScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(activitiesProvider(tripId));

    return activitiesAsync.when(
      loading: () => const CenteredLoader(),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.read(activitiesProvider(tripId).notifier).refresh(tripId),
      ),
      data: (activities) => activities.isEmpty
          ? _EmptyActivities(tripId: tripId)
          : RefreshIndicator(
              onRefresh: () =>
                  ref.read(activitiesProvider(tripId).notifier).refresh(tripId),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: activities.length,
                itemBuilder: (context, index) => _ActivityCard(
                  activity: activities[index],
                  onDelete: () => ref
                      .read(activitiesProvider(tripId).notifier)
                      .deleteActivity(tripId, activities[index].id),
                ),
              ),
            ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onDelete;

  const _ActivityCard({required this.activity, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final timeFmt = DateFormat('HH:mm');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceVariant,
          child: Icon(
            Activity.categoryIcon(activity.category),
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(activity.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (activity.location != null)
              Text(activity.location!,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            if (activity.startTime != null)
              Text(
                timeFmt.format(activity.startTime!),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.primary),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.error),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _EmptyActivities extends StatelessWidget {
  final String tripId;
  const _EmptyActivities({required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.map_outlined, size: 56, color: AppColors.textHint),
          const SizedBox(height: 12),
          const Text('No activities yet'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.push('/trips/$tripId/activities/new'),
            icon: const Icon(Icons.add),
            label: const Text('Add activity'),
          ),
        ],
      ),
    );
  }
}
