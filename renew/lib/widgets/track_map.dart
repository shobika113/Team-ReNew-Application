import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/map_service.dart';

class TrackMap extends StatefulWidget {
  const TrackMap({super.key});

  @override
  State<TrackMap> createState() => _TrackMapState();
}

class _TrackMapState extends State<TrackMap> {
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _loadTrack();
  }

  Future<void> _loadTrack() async {
    final polylines = await MapService.loadTrackPolylines(
      "assets/data/optimal_line.csv",
      
    );

    setState(() {
      _polylines = polylines;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(11.12861953668982,77.18575193762456), // Lusail
        zoom: 16,
      ),
      polylines: _polylines,
      zoomControlsEnabled: false,
      myLocationEnabled: false,
    );
  }
}
