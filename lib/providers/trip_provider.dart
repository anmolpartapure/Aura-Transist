import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/trip_model.dart';

class TripProvider extends ChangeNotifier {
  TripModel? _currentTrip;
  bool _isLoading = false;

  TripModel? get currentTrip => _currentTrip;
  bool get isLoading => _isLoading;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> startTrip({
    required String driverId,
    required String busNumber,
    required String routeName,
    double? initialLat,
    double? initialLng,
    double? initialSpeed,
  }) async {
    _isLoading = true;
    notifyListeners();

    var success = false;
    try {
      final tripId = _firestore.collection('trips').doc().id;
      final now = DateTime.now();

      final trip = TripModel(
        tripId: tripId,
        driverId: driverId,
        busNumber: busNumber,
        routeName: routeName,
        startTime: now,
        status: 'active',
        currentLat: initialLat,
        currentLng: initialLng,
        currentSpeed: initialSpeed,
      );

      await _firestore.collection('trips').doc(tripId).set(trip.toMap());
      _currentTrip = trip;
      success = true;
    } catch (e) {
      debugPrint('Error starting trip: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return success;
  }

  Future<bool> endTrip() async {
    if (_currentTrip == null) return false;

    _isLoading = true;
    notifyListeners();

    var success = false;
    try {
      final updatedTrip = TripModel(
        tripId: _currentTrip!.tripId,
        driverId: _currentTrip!.driverId,
        busNumber: _currentTrip!.busNumber,
        routeName: _currentTrip!.routeName,
        startTime: _currentTrip!.startTime,
        endTime: DateTime.now(),
        status: 'completed',
        currentLat: _currentTrip!.currentLat,
        currentLng: _currentTrip!.currentLng,
        currentSpeed: _currentTrip!.currentSpeed,
      );

      await _firestore
          .collection('trips')
          .doc(_currentTrip!.tripId)
          .update(updatedTrip.toMap());

      _currentTrip = null;
      success = true;
    } catch (e) {
      debugPrint('Error ending trip: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return success;
  }

  Future<void> updateTripLocation(
    double lat,
    double lng,
    double speed,
  ) async {
    if (_currentTrip == null) return;

    try {
      await _firestore.collection('trips').doc(_currentTrip!.tripId).update({
        'currentLat': lat,
        'currentLng': lng,
        'currentSpeed': speed,
      });

      _currentTrip = TripModel(
        tripId: _currentTrip!.tripId,
        driverId: _currentTrip!.driverId,
        busNumber: _currentTrip!.busNumber,
        routeName: _currentTrip!.routeName,
        startTime: _currentTrip!.startTime,
        status: _currentTrip!.status,
        currentLat: lat,
        currentLng: lng,
        currentSpeed: speed,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating trip location: $e');
    }
  }

  Stream<TripModel?> get activeTripStream {
    return _firestore
        .collection('trips')
        .where('status', isEqualTo: 'active')
        .orderBy('startTime', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return null;
      }

      final data = snapshot.docs.first.data();
      return TripModel.fromMap(data);
    });
  }

  Stream<List<TripModel>> get activeTripsStream {
    return _firestore
        .collection('trips')
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TripModel.fromMap(doc.data()))
          .toList();
    });
  }

  Stream<TripModel?> tripStream(String tripId) {
    return _firestore.collection('trips').doc(tripId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return TripModel.fromMap(snapshot.data()!);
    });
  }
}
