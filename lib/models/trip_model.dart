import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  final String tripId;
  final String driverId;
  final String busNumber;
  final String routeName;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final double? currentLat;
  final double? currentLng;
  final double? currentSpeed;

  TripModel({
    required this.tripId,
    required this.driverId,
    required this.busNumber,
    required this.routeName,
    required this.startTime,
    this.endTime,
    required this.status,
    this.currentLat,
    this.currentLng,
    this.currentSpeed,
  });

  factory TripModel.fromMap(Map<String, dynamic> map) {
    final dynamic startTimeData = map['startTime'];
    final dynamic endTimeData = map['endTime'];

    DateTime parseDateTime(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }
      if (value is DateTime) {
        return value;
      }
      return DateTime.now();
    }

    return TripModel(
      tripId: map['tripId'] as String,
      driverId: map['driverId'] as String,
      busNumber: map['busNumber'] as String? ?? 'BUS101',
      routeName: map['routeName'] as String,
      startTime: parseDateTime(startTimeData),
      endTime: endTimeData == null ? null : parseDateTime(endTimeData),
      status: map['status'] as String? ?? 'active',
      currentLat: (map['currentLat'] as num?)?.toDouble(),
      currentLng: (map['currentLng'] as num?)?.toDouble(),
      currentSpeed: (map['currentSpeed'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tripId': tripId,
      'driverId': driverId,
      'busNumber': busNumber,
      'routeName': routeName,
      'startTime': startTime,
      'endTime': endTime,
      'status': status,
      'currentLat': currentLat,
      'currentLng': currentLng,
      'currentSpeed': currentSpeed,
    };
  }
}
