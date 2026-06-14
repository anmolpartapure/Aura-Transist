import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapWidget extends StatefulWidget {
  final MapController mapController;
  final LatLng center;
  final double zoom;
  final LatLng? passengerLocation;
  final LatLng? driverLocation;
  final LatLng? pickupLocation;
  final LatLng? destinationLocation;
  final List<LatLng> routePoints;
  final List<LatLng> connectionPoints;
  final void Function(LatLng) onMapTap;
  final VoidCallback onRecenter;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const MapWidget({
    super.key,
    required this.mapController,
    required this.center,
    required this.zoom,
    this.passengerLocation,
    this.driverLocation,
    this.pickupLocation,
    this.destinationLocation,
    required this.routePoints,
    required this.connectionPoints,
    required this.onMapTap,
    required this.onRecenter,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.center != oldWidget.center || widget.zoom != oldWidget.zoom) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.mapController.move(widget.center, widget.zoom);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];

    if (widget.pickupLocation != null) {
      markers.add(
        Marker(
          width: 44,
          height: 44,
          point: widget.pickupLocation!,
          builder: (ctx) => const Icon(
            Icons.circle,
            color: Colors.greenAccent,
            size: 28,
          ),
        ),
      );
    }

    if (widget.destinationLocation != null) {
      markers.add(
        Marker(
          width: 44,
          height: 44,
          point: widget.destinationLocation!,
          builder: (ctx) => const Icon(
            Icons.flag,
            color: Colors.redAccent,
            size: 32,
          ),
        ),
      );
    }

    if (widget.passengerLocation != null) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: widget.passengerLocation!,
          builder: (ctx) => const Icon(
            Icons.person_pin_circle,
            color: Colors.blueAccent,
            size: 36,
          ),
        ),
      );
    }

    if (widget.driverLocation != null) {
      markers.add(
        Marker(
          width: 42,
          height: 42,
          point: widget.driverLocation!,
          builder: (ctx) => const Icon(
            Icons.directions_bus,
            color: Colors.orangeAccent,
            size: 34,
          ),
        ),
      );
    }

    final routePolyline = widget.routePoints.isNotEmpty
        ? Polyline(
            points: widget.routePoints,
            strokeWidth: 5,
            color: Colors.cyanAccent,
            isDotted: false,
          )
        : null;

    final connectionPolyline = widget.connectionPoints.length >= 2
        ? Polyline(
            points: widget.connectionPoints,
            strokeWidth: 4,
            color: Colors.yellowAccent,
            isDotted: true,
          )
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          FlutterMap(
            mapController: widget.mapController,
            options: MapOptions(
              center: widget.center,
              zoom: widget.zoom,
              onTap: (_, latlng) => widget.onMapTap(latlng),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.aura_transit',
              ),
              if (routePolyline != null)
                PolylineLayer(
                  polylines: [routePolyline],
                ),
              if (connectionPolyline != null)
                PolylineLayer(
                  polylines: [connectionPolyline],
                ),
              MarkerLayer(markers: markers),
            ],
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildActionButton(
                  icon: Icons.my_location,
                  label: 'Recenter',
                  onTap: widget.onRecenter,
                ),
                const SizedBox(height: 8),
                _buildActionButton(
                  icon: Icons.zoom_in,
                  label: 'Zoom in',
                  onTap: widget.onZoomIn,
                ),
                const SizedBox(height: 8),
                _buildActionButton(
                  icon: Icons.zoom_out,
                  label: 'Zoom out',
                  onTap: widget.onZoomOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color.fromRGBO(0, 0, 0, 0.55),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
