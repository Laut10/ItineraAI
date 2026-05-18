import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/trips_provider.dart';
import '../../../common/widgets/loading_overlay.dart';
import '../../../common/widgets/error_view.dart';
import '../../../common/theme/app_colors.dart';
import '../../activities/screens/activities_screen.dart';
import '../../expenses/screens/expenses_screen.dart';

class TripDetailScreen extends ConsumerWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripDetailProvider(tripId));

    return tripAsync.when(
      loading: () => const Scaffold(body: CenteredLoader()),
      error: (error, _) => Scaffold(body: ErrorView(message: error.toString())),
      data: (trip) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(trip.title),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/home'),
            ),
            bottom: const TabBar(
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: [
                Tab(icon: Icon(Icons.map_outlined), text: 'Itinerary'),
                Tab(icon: Icon(Icons.receipt_outlined), text: 'Expenses'),
                Tab(icon: Icon(Icons.chat_bubble_outline), text: 'Chat'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () => context.push('/trips/$tripId/chat'),
              ),
            ],
          ),
          body: TabBarView(
            children: [
              ActivitiesScreen(tripId: tripId),
              ExpensesScreen(tripId: tripId),
              _ChatTab(tripId: tripId),
            ],
          ),
          floatingActionButton: _TripFab(tripId: tripId),
        ),
      ),
    );
  }
}

class _ChatTab extends StatelessWidget {
  final String tripId;
  const _ChatTab({required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () => context.push('/trips/$tripId/chat'),
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text('Open Chat'),
      ),
    );
  }
}

class _TripFab extends StatelessWidget {
  final String tripId;
  const _TripFab({required this.tripId});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.push('/trips/$tripId/activities/new'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      child: const Icon(Icons.add),
    );
  }
}
