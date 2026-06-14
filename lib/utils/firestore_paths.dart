import '../core/constants/app_constants.dart';

class FirestorePaths {
  FirestorePaths._();

  static String user(String uid) => '${AppConstants.usersCollection}/$uid';

  static String trip(String tripId) =>
      '${AppConstants.tripsCollection}/$tripId';

  static String driverLocation(String driverId) =>
      '${AppConstants.driverLocationsCollection}/$driverId';

  static String route(String routeId) =>
      '${AppConstants.routesCollection}/$routeId';

  static String favorite(String uid, String routeId) =>
      '${AppConstants.favoritesCollection}/$uid/routes/$routeId';
}
