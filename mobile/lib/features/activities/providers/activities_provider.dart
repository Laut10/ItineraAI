import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/activity.dart';

final activitiesProvider =
    AsyncNotifierProviderFamily<ActivitiesNotifier, List<Activity>, String>(
        ActivitiesNotifier.new);

class ActivitiesNotifier
    extends FamilyAsyncNotifier<List<Activity>, String> {
  @override
  Future<List<Activity>> build(String tripId) => _fetch(tripId);

  Future<List<Activity>> _fetch(String tripId) async {
    final data = await DioClient.instance
        .get<List<dynamic>>(ApiConstants.activities(tripId));
    return data
        .map((e) => Activity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createActivity(String tripId, Map<String, dynamic> body) async {
    final data = await DioClient.instance.post<Map<String, dynamic>>(
      ApiConstants.activities(tripId),
      data: body,
    );
    final activity = Activity.fromJson(data);
    state = AsyncData([...state.valueOrNull ?? [], activity]);
  }

  Future<void> deleteActivity(String tripId, String activityId) async {
    await DioClient.instance
        .delete(ApiConstants.activity(tripId, activityId));
    state = AsyncData(
      state.valueOrNull?.where((a) => a.id != activityId).toList() ?? [],
    );
  }

  Future<void> refresh(String tripId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(tripId));
  }
}
