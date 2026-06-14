import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/trip_model.dart';
import '../providers/trip_provider.dart';
import '../providers/map_provider.dart';
import '../services/location_service.dart';
import '../widgets/map_widget.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  late final MapController _mapController;
  double _zoom = 13;
  static const LatLng _defaultCenter = LatLng(37.7749, -122.4194);

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  void _recenter(MapProvider provider) {
    final center = provider.currentPosition != null
        ? LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude)
        : provider.pickupPoint ?? provider.destinationPoint ?? _defaultCenter;
    _mapController.move(center, _zoom);
  }

  void _setDestination(LatLng location) {
    final provider = context.read<MapProvider>();
    provider.setDestination(location);
  }

  void _zoomIn() {
    _zoom = (_zoom + 1).clamp(5, 18);
    _mapController.move(_mapController.center, _zoom);
  }

  void _zoomOut() {
    _zoom = (_zoom - 1).clamp(5, 18);
    _mapController.move(_mapController.center, _zoom);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MapProvider()..initialize(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Live Tracking'), centerTitle: true),
        body: Consumer<MapProvider>(
          builder: (context, mapProvider, child) {
            final selectedTripId = ModalRoute.of(context)?.settings.arguments as String?;
            final tripStream = selectedTripId != null
                ? context.read<TripProvider>().tripStream(selectedTripId)
                : context.read<TripProvider>().activeTripStream;

            return StreamBuilder<TripModel?>(
              stream: tripStream,
              builder: (context, snapshot) {
                final activeTrip = snapshot.data;
                if (activeTrip != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    mapProvider.updateActiveTripLocation(activeTrip);
                  });
                }

                final driverLocation = activeTrip?.currentLat != null && activeTrip?.currentLng != null
                    ? LatLng(activeTrip!.currentLat!, activeTrip.currentLng!)
                    : null;

                final passengerLocation = mapProvider.currentPosition != null
                    ? LatLng(mapProvider.currentPosition!.latitude, mapProvider.currentPosition!.longitude)
                    : mapProvider.pickupPoint;

                final List<LatLng> connectionPoints = passengerLocation != null && driverLocation != null
                    ? <LatLng>[passengerLocation, driverLocation]
                    : <LatLng>[];

                final center = connectionPoints.isNotEmpty
                    ? LatLng(
                        (connectionPoints.first.latitude + connectionPoints.last.latitude) / 2,
                        (connectionPoints.first.longitude + connectionPoints.last.longitude) / 2,
                      )
                    : driverLocation ??
                        (mapProvider.currentPosition != null
                            ? LatLng(mapProvider.currentPosition!.latitude, mapProvider.currentPosition!.longitude)
                            : mapProvider.pickupPoint ?? mapProvider.destinationPoint ?? _defaultCenter);

                return Column(
                  children: [
                    Expanded(
                      child: mapProvider.error != null
                          ? _buildError(mapProvider.error!)
                          : MapWidget(
                              mapController: _mapController,
                              center: center,
                              zoom: _zoom,
                              passengerLocation: passengerLocation,
                              driverLocation: driverLocation,
                              pickupLocation: mapProvider.pickupPoint ?? passengerLocation,
                              destinationLocation: mapProvider.destinationPoint,
                              routePoints: mapProvider.routeInfo?.points ?? [],
                              connectionPoints: connectionPoints,
                              onMapTap: _setDestination,
                              onRecenter: () => _recenter(mapProvider),
                              onZoomIn: _zoomIn,
                              onZoomOut: _zoomOut,
                            ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(
                        color: Colors.black,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow('Current status', activeTrip == null ? 'Waiting for active trip' : 'Active trip detected'),
                          const SizedBox(height: 12),
                          if (mapProvider.routeInfo != null) ...[
                            _buildInfoRow('Distance', '${mapProvider.routeInfo!.distanceKm.toStringAsFixed(1)} km'),
                            const SizedBox(height: 8),
                            _buildInfoRow('ETA', '${mapProvider.routeInfo!.durationMinutes.toStringAsFixed(0)} min'),
                          ] else ...[
                            const Text(
                              'Tap a location on the map to set destination and draw the route.',
                              style: TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: mapProvider.currentPosition != null
                                      ? () {
                                          mapProvider.setPickup(LatLng(mapProvider.currentPosition!.latitude, mapProvider.currentPosition!.longitude));
                                          _recenter(mapProvider);
                                        }
                                      : null,
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent.shade700),
                                  child: const Text('Set Pickup Here'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: mapProvider.destinationPoint != null ? () => _recenter(mapProvider) : null,
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey.shade900),
                                  child: const Text('Center Map'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildError(String message) {
    return Container(
      color: Colors.red.shade900,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        textAlign: TextAlign.center,
      ),
    );
  }
}
