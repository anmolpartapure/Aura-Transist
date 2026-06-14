import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/trip_model.dart';
import '../services/location_service.dart';
import '../services/route_service.dart';

class MapProvider extends ChangeNotifier {
  Position? _currentPosition;
  bool _isLoading = false;
  String? _error;
  StreamSubscription<Position>? _positionSubscription;
  RouteInfo? _routeInfo;
  TripModel? _activeTrip;
  LatLng? _pickupPoint;
  LatLng? _destinationPoint;

  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get error => _error;
  RouteInfo? get routeInfo => _routeInfo;
  TripModel? get activeTrip => _activeTrip;
  LatLng? get pickupPoint => _pickupPoint;
  LatLng? get destinationPoint => _destinationPoint;

  Future<void> initialize({
    LatLng? pickup,
    LatLng? destination,
  }) async {
    _setLoading(true);
    _pickupPoint = pickup;
    _destinationPoint = destination;

    var position = await LocationService.instance.getLastKnownPosition();
    if (position == null) {
      position = await LocationService.instance.getCurrentPosition();
    }

    if (position != null) {
      _currentPosition = position;
      if (_pickupPoint == null) {
        _pickupPoint = LatLng(position.latitude, position.longitude);
      }
    }

    if (_pickupPoint != null && _destinationPoint != null) {
      await _loadRoute();
    }

    _subscribeToLocation();
    _setLoading(false);
  }

  void setPickup(LatLng location) {
    _pickupPoint = location;
    notifyListeners();
    _updateRoute();
  }

  void setDestination(LatLng location) {
    _destinationPoint = location;
    notifyListeners();
    _updateRoute();
  }

  Future<void> refreshRoute() async {
    await _loadRoute();
  }

  void updateActiveTripLocation(TripModel activeTrip) {
    _activeTrip = activeTrip;
    notifyListeners();
  }

  void _updateRoute() {
    if (_pickupPoint != null && _destinationPoint != null) {
      _loadRoute();
    } else {
      _routeInfo = null;
      notifyListeners();
    }
  }

  Future<void> _loadRoute() async {
    if (_pickupPoint == null || _destinationPoint == null) return;
    _setLoading(true);
    _error = null;

    try {
      final route = await RouteService.instance.fetchRoute(
        origin: _pickupPoint!,
        destination: _destinationPoint!,
      );
      _routeInfo = route;
    } catch (e) {
      _error = 'Unable to load route. Please try again.';
    }

    _setLoading(false);
  }

  void _subscribeToLocation() {
    _positionSubscription?.cancel();
    _positionSubscription = LocationService.instance.getPositionStream().listen(
      (position) {
        _currentPosition = position;
        if (_pickupPoint == null) {
          _pickupPoint = LatLng(position.latitude, position.longitude);
        }
        notifyListeners();
      },
      onError: (error) {
        _error = 'Unable to stream location updates.';
        notifyListeners();
      },
    );
  }

  void disposeStream() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  @override
  void dispose() {
    disposeStream();
    super.dispose();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
