class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://localhost:3000/api/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Users
  static const String updateProfile = '/users/me';

  // Trips
  static const String trips = '/trips';

  // Activities
  static String activities(String tripId) => '/trips/$tripId/activities';
  static String activity(String tripId, String id) => '/trips/$tripId/activities/$id';
  static String reorderActivities(String tripId) => '/trips/$tripId/activities/reorder';

  // Reservations
  static String reservations(String tripId) => '/trips/$tripId/reservations';
  static String reservation(String tripId, String id) => '/trips/$tripId/reservations/$id';

  // Expenses
  static String expenses(String tripId) => '/trips/$tripId/expenses';
  static String expenseSummary(String tripId) => '/trips/$tripId/expenses/summary';

  // Chat
  static String messages(String tripId) => '/trips/$tripId/messages';

  // Maps
  static const String placesSearch = '/maps/search';
  static const String placeDetails = '/maps/details';

  // Files
  static const String upload = '/files/upload';

  // AI
  static const String generateItinerary = '/ai/itinerary';
  static const String suggestActivities = '/ai/suggest';

  // Notifications
  static const String registerToken = '/notifications/token';
}
