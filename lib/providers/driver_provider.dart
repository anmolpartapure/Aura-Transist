import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverProvider extends ChangeNotifier {
  bool _isOnline = false;
  bool _isLoading = false;

  bool get isOnline => _isOnline;
  bool get isLoading => _isLoading;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> toggleOnlineStatus(String driverId, bool status) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection('users').doc(driverId).update({
        'isOnline': status,
        'lastStatusUpdate': FieldValue.serverTimestamp(),
      });

      _isOnline = status;
    } catch (e) {
      debugPrint('Error toggling online status: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDriverStatus(String driverId) async {
    try {
      final doc = await _firestore.collection('users').doc(driverId).get();
      if (doc.exists) {
        _isOnline = doc['isOnline'] as bool? ?? false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading driver status: $e');
    }
  }
}
