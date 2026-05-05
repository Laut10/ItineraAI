import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/trips/screens/home_screen.dart';
import '../../features/trips/screens/create_trip_screen.dart';
import '../../features/trips/screens/trip_detail_screen.dart';
import '../../features/activities/screens/create_activity_screen.dart';
import '../../features/expenses/screens/expenses_screen.dart';
import '../../features/expenses/screens/create_expense_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      if (!isAuthenticated && !isAuthRoute) return '/auth/login';
      if (isAuthenticated && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      // Auth
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Main
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/trips/new',
        builder: (context, state) => const CreateTripScreen(),
      ),
      GoRoute(
        path: '/trips/:tripId',
        builder: (context, state) => TripDetailScreen(
          tripId: state.pathParameters['tripId']!,
        ),
        routes: [
          GoRoute(
            path: 'activities/new',
            builder: (context, state) => CreateActivityScreen(
              tripId: state.pathParameters['tripId']!,
            ),
          ),
          GoRoute(
            path: 'expenses',
            builder: (context, state) => ExpensesScreen(
              tripId: state.pathParameters['tripId']!,
            ),
          ),
          GoRoute(
            path: 'expenses/new',
            builder: (context, state) => CreateExpenseScreen(
              tripId: state.pathParameters['tripId']!,
            ),
          ),
          GoRoute(
            path: 'chat',
            builder: (context, state) => ChatScreen(
              tripId: state.pathParameters['tripId']!,
            ),
          ),
        ],
      ),

      // Profile
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});
