import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/trip.dart';

final tripsProvider =
    AsyncNotifierProvider<TripsNotifier, List<Trip>>(() => TripsNotifier());

class TripsNotifier extends AsyncNotifier<List<Trip>> {
  @override
  Future<List<Trip>> build() => _fetchTrips();

  Future<List<Trip>> _fetchTrips() async {
    final data = await DioClient.instance.get<List<dynamic>>(ApiConstants.trips);
    return data.map((e) => Trip.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Trip> createTrip(Map<String, dynamic> body) async {
    final data = await DioClient.instance.post<Map<String, dynamic>>(
      ApiConstants.trips,
      data: body,
    );
    final trip = Trip.fromJson(data);
    state = AsyncData([trip, ...state.valueOrNull ?? []]);
    return trip;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchTrips);
  }
}

final tripDetailProvider =
    AsyncNotifierProviderFamily<TripDetailNotifier, Trip, String>(
        TripDetailNotifier.new);

class TripDetailNotifier extends FamilyAsyncNotifier<Trip, String> {
  @override
  Future<Trip> build(String tripId) async {
    final data = await DioClient.instance
        .get<Map<String, dynamic>>('${ApiConstants.trips}/$tripId');
    return Trip.fromJson(data);
  }
}
