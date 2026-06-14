import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteService {
  RouteService._();

  static final RouteService instance = RouteService._();

  final http.Client _httpClient = http.Client();

  Future<RouteInfo?> fetchRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson&steps=false',
    );

    final response = await _httpClient.get(url);
    if (response.statusCode != 200) {
      return null;
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['code'] != 'Ok') {
      return null;
    }

    final routes = body['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      return null;
    }

    final routeData = routes.first as Map<String, dynamic>;
    final geometry = routeData['geometry'] as Map<String, dynamic>?;
    final coordinates = geometry?['coordinates'] as List<dynamic>?;
    if (coordinates == null) {
      return null;
    }

    final points = coordinates
        .map((item) {
          final pair = item as List<dynamic>;
          if (pair.length < 2) return null;
          return LatLng(
            (pair[1] as num).toDouble(),
            (pair[0] as num).toDouble(),
          );
        })
        .whereType<LatLng>()
        .toList();

    final distanceMeters = (routeData['distance'] as num?)?.toDouble() ?? 0;
    final durationSeconds = (routeData['duration'] as num?)?.toDouble() ?? 0;

    return RouteInfo(
      points: points,
      distanceKm: distanceMeters / 1000,
      durationMinutes: durationSeconds / 60,
    );
  }
}

class RouteInfo {
  final List<LatLng> points;
  final double distanceKm;
  final double durationMinutes;

  RouteInfo({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
  });
}
