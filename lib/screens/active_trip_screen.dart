import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/trip_model.dart';
import '../providers/auth_provider.dart';
import '../providers/map_provider.dart';
import '../providers/trip_provider.dart';
import '../services/location_service.dart';
import '../widgets/map_widget.dart';

class ActiveTripScreen extends StatefulWidget {
  const ActiveTripScreen({super.key});

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late MapProvider _mapProvider;
  final TextEditingController _busNumberController = TextEditingController(text: 'BUS101');
  final TextEditingController _routeNameController = TextEditingController(text: 'Downtown Loop');

  StreamSubscription<Position>? _positionSubscription;
  bool _isLoading = false;
  String? _statusMessage;

  static const LatLng _defaultCenter = LatLng(37.7749, -122.4194);

  final Color _bgDark = const Color(0xFF070B14);
  final Color _surfaceColor = const Color(0xFF151924);
  final Color _accentCyan = const Color(0xFF00F0FF);
  final Color _textSecondary = const Color(0xFF8B93A5);
  final Color _accentRed = const Color(0xFFFF3366);

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(_pulseController);
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _pulseController.dispose();
    _busNumberController.dispose();
    _routeNameController.dispose();
    super.dispose();
  }

  Future<void> _startTrip() async {
    final authProvider = context.read<AuthProvider>();
    final tripProvider = context.read<TripProvider>();
    final mapProvider = _mapProvider;

    if (authProvider.userModel == null) {
      _updateStatus('Refreshing driver profile...');
      final reloaded = await authProvider.reloadUser();
      if (!mounted) return;
      if (!reloaded || authProvider.userModel == null) {
        _updateStatus('Driver profile not found. Please log in again.');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Requesting location permission...';
    });

    final permission = await LocationService.instance.requestPermission();
    if (!mounted) return;
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Location permission is required to start a live trip.';
      });
      return;
    }

    final position = await LocationService.instance.getCurrentPosition();
    final success = await tripProvider.startTrip(
      driverId: authProvider.userModel!.uid,
      busNumber: _busNumberController.text.trim().isEmpty ? 'BUS101' : _busNumberController.text.trim(),
      routeName: _routeNameController.text.trim().isEmpty ? 'Downtown Loop' : _routeNameController.text.trim(),
      initialLat: position?.latitude,
      initialLng: position?.longitude,
      initialSpeed: position?.speed,
    );

    if (!success) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Unable to start the trip. Try again.';
      });
      return;
    }

    if (!mounted) return;
    _subscribeLocationUpdates();
    if (position != null) {
      mapProvider.setPickup(LatLng(position.latitude, position.longitude));
    } else {
      _updateStatus('Trip started, waiting for GPS signal.');
    }

    setState(() {
      _isLoading = false;
      _statusMessage = 'Trip started. Live location updates are active.';
    });
  }

  void _subscribeLocationUpdates() {
    _positionSubscription?.cancel();
    final tripProvider = context.read<TripProvider>();
    final mapProvider = _mapProvider;

    _positionSubscription = LocationService.instance.getPositionStream().listen(
      (position) async {
        await tripProvider.updateTripLocation(
          position.latitude,
          position.longitude,
          position.speed,
        );

        mapProvider.setPickup(LatLng(position.latitude, position.longitude));
        if (mapProvider.destinationPoint != null) {
          await mapProvider.refreshRoute();
        }

        _updateStatus('Live coordinates updated at ${_formatTime(DateTime.now())}.');
      },
      onError: (error) {
        debugPrint('Location stream error: $error');
        _updateStatus('Unable to read location. Please check GPS and try again.');
      },
    );
  }

  Future<void> _endTrip() async {
    final tripProvider = context.read<TripProvider>();
    _positionSubscription?.cancel();

    setState(() {
      _isLoading = true;
      _statusMessage = 'Ending trip...';
    });

    final success = await tripProvider.endTrip();
    if (success) {
      if (!mounted) return;
      Navigator.pop(context);
    } else {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Unable to complete trip ending. Try again.';
      });
    }
  }

  void _updateStatus(String message) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
    });
  }

  String _formatTime(DateTime dateTime) {
    final hours = dateTime.hour.toString().padLeft(2, '0');
    final minutes = dateTime.minute.toString().padLeft(2, '0');
    final seconds = dateTime.second.toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void _recenter(MapProvider provider) {
    final center = provider.currentPosition != null
        ? LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude)
        : provider.pickupPoint ?? provider.destinationPoint ?? _defaultCenter;
    _mapController.move(center, _mapController.zoom);
  }

  void _zoomIn() {
    final zoom = _mapController.zoom + 1;
    _mapController.move(_mapController.center, zoom.clamp(5, 18));
  }

  void _zoomOut() {
    final zoom = _mapController.zoom - 1;
    _mapController.move(_mapController.center, zoom.clamp(5, 18));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MapProvider>(
      create: (_) => MapProvider()..initialize(),
      child: Consumer<MapProvider>(
        builder: (context, mapProvider, child) {
          _mapProvider = mapProvider;
          final tripProvider = context.watch<TripProvider>();
          final activeTrip = tripProvider.currentTrip;
          final hasActiveTrip = activeTrip != null;
          final driverLocation = activeTrip != null && activeTrip.currentLat != null && activeTrip.currentLng != null
              ? LatLng(activeTrip.currentLat!, activeTrip.currentLng!)
              : null;
          final center = driverLocation ??
              (mapProvider.currentPosition != null
                  ? LatLng(mapProvider.currentPosition!.latitude, mapProvider.currentPosition!.longitude)
                  : mapProvider.pickupPoint ?? mapProvider.destinationPoint ?? _defaultCenter);

          return Scaffold(
            backgroundColor: _bgDark,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                'Active Trip',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: _surfaceColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: _accentCyan.withAlpha(77), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: _accentCyan.withAlpha(13),
                              blurRadius: 20,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: _accentCyan.withAlpha(25),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.directions_bus,
                                        color: _accentCyan,
                                        size: 40,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          hasActiveTrip ? activeTrip.busNumber : 'Ready to start',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          hasActiveTrip ? activeTrip.routeName : 'Enter route details to begin',
                                          style: TextStyle(color: _textSecondary, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: hasActiveTrip ? _accentRed.withAlpha(30) : _accentCyan.withAlpha(25),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    hasActiveTrip ? 'LIVE' : 'READY',
                                    style: TextStyle(
                                      color: hasActiveTrip ? _accentRed : _accentCyan,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (!hasActiveTrip) ...[
                              _buildInputField(
                                label: 'Bus Number',
                                controller: _busNumberController,
                                hintText: 'BUS101',
                              ),
                              const SizedBox(height: 16),
                              _buildInputField(
                                label: 'Route Name',
                                controller: _routeNameController,
                                hintText: 'Downtown Loop',
                              ),
                            ] else ...[
                              _buildDetailRow('Trip ID', activeTrip.tripId),
                              const SizedBox(height: 10),
                              _buildDetailRow('Started', _formatTime(activeTrip.startTime.toLocal())),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      Container(
                        height: 320,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: MapWidget(
                          mapController: _mapController,
                          center: center,
                          zoom: 13,
                          passengerLocation: mapProvider.pickupPoint,
                          driverLocation: driverLocation,
                          pickupLocation: mapProvider.pickupPoint,
                          destinationLocation: mapProvider.destinationPoint,
                          routePoints: mapProvider.routeInfo?.points ?? [],
                          connectionPoints: driverLocation != null && mapProvider.pickupPoint != null
                              ? <LatLng>[mapProvider.pickupPoint!, driverLocation]
                              : <LatLng>[],
                          onMapTap: (latlng) => mapProvider.setDestination(latlng),
                          onRecenter: () => _recenter(mapProvider),
                          onZoomIn: _zoomIn,
                          onZoomOut: _zoomOut,
                        ),
                      ),

                      const SizedBox(height: 18),
                      if (mapProvider.routeInfo != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: _surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInfoRow('Distance', '${mapProvider.routeInfo!.distanceKm.toStringAsFixed(1)} km'),
                              const SizedBox(height: 8),
                              _buildInfoRow('Estimated duration', '${mapProvider.routeInfo!.durationMinutes.toStringAsFixed(0)} min'),
                            ],
                          ),
                        ),

                      const SizedBox(height: 18),
                      _locationCard(hasActiveTrip, activeTrip),

                      const SizedBox(height: 20),
                      if (_statusMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            _statusMessage!,
                            style: TextStyle(color: _textSecondary, fontSize: 14),
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : hasActiveTrip ? _endTrip : _startTrip,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hasActiveTrip ? _accentRed : _accentCyan,
                                foregroundColor: _bgDark,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: Text(
                                _isLoading ? 'Please wait...' : hasActiveTrip ? 'END TRIP' : 'START LIVE TRIP',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _recenter(mapProvider),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey.shade900,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text('RECENTER'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: _textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: _textSecondary.withAlpha(160)),
            filled: true,
            fillColor: Colors.white12,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: _textSecondary, fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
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

  Widget _locationCard(bool hasActiveTrip, TripModel? trip) {
    final currentLat = trip?.currentLat;
    final currentLng = trip?.currentLng;
    final currentSpeed = trip?.currentSpeed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Location',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  FadeTransition(
                    opacity: _pulseAnimation,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: hasActiveTrip ? _accentRed : _accentCyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasActiveTrip ? 'Tracking' : 'Ready',
                    style: TextStyle(
                      color: hasActiveTrip ? _accentRed : _accentCyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            currentLat != null && currentLng != null
                ? 'Position: ${currentLat.toStringAsFixed(5)}, ${currentLng.toStringAsFixed(5)}'
                : 'Awaiting GPS signal...',
            style: TextStyle(color: _textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            currentSpeed != null ? 'Current speed: ${currentSpeed.toStringAsFixed(1)} km/h' : 'Speed unavailable',
            style: TextStyle(color: _textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

}
