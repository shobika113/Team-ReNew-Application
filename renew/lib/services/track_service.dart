import 'dart:math';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TrackPoint {
  final LatLng pos;
  final double s; // cumulative distance (meters)

  TrackPoint(this.pos, this.s);
}

class TrackService {
  static const double _earthRadius = 6371000.0; // meters

  /// Load track CSV and compute cumulative distance
  static Future<List<TrackPoint>> loadTrack(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final lines = raw.split('\n');

    final List<TrackPoint> track = [];

    double s = 0.0;
    LatLng? prev;

    for (int i = 1; i < lines.length; i++) {
      final row = lines[i].trim();
      if (row.isEmpty) continue;

      final parts = row.split(',');
      final lat = double.parse(parts[0]);
      final lon = double.parse(parts[1]);
      final curr = LatLng(lat, lon);

      if (prev != null) {
        s += _haversine(prev, curr);
      }

      track.add(TrackPoint(curr, s));
      prev = curr;
    }

    return track;
  }

  /// Project GPS point onto track → return distance s (meters)
  static double projectToTrack(
    double lat,
    double lon,
    List<TrackPoint> track,
  ) {
    double minDistSq = double.infinity;
    double bestS = 0.0;

    for (int i = 0; i < track.length - 1; i++) {
      final p1 = track[i];
      final p2 = track[i + 1];

      final res = _projectOnSegment(lat, lon, p1, p2);
      if (res["distSq"]! < minDistSq) {
        minDistSq = res["distSq"]!;
        bestS = res["s"]!;
      }
    }
    return bestS;
  }

  // ---------------- HELPERS ----------------

  static Map<String, double> _projectOnSegment(
    double lat,
    double lon,
    TrackPoint a,
    TrackPoint b,
  ) {
    // Use midpoint latitude for longitude scaling
    final lat0 = (a.pos.latitude + b.pos.latitude) * 0.5;

    final ax = _lonToX(a.pos.longitude, lat0);
    final ay = _latToY(a.pos.latitude);
    final bx = _lonToX(b.pos.longitude, lat0);
    final by = _latToY(b.pos.latitude);
    final px = _lonToX(lon, lat0);
    final py = _latToY(lat);

    final abx = bx - ax;
    final aby = by - ay;
    final apx = px - ax;
    final apy = py - ay;

    final denom = abx * abx + aby * aby;
    final t = denom == 0 ? 0 : (apx * abx + apy * aby) / denom;
    final tc = t.clamp(0.0, 1.0);

    final projx = ax + tc * abx;
    final projy = ay + tc * aby;

    final dx = projx - px;
    final dy = projy - py;

    final distSq = dx * dx + dy * dy;
    final s = a.s + tc * (b.s - a.s);

    return {"distSq": distSq, "s": s};
  }

  static double _latToY(double lat) =>
      _earthRadius * _degToRad(lat);

  static double _lonToX(double lon, double lat0) =>
      _earthRadius * cos(_degToRad(lat0)) * _degToRad(lon);

  static double _degToRad(double deg) => deg * pi / 180.0;

  static double _haversine(LatLng a, LatLng b) {
    final dLat = _degToRad(b.latitude - a.latitude);
    final dLon = _degToRad(b.longitude - a.longitude);

    final lat1 = _degToRad(a.latitude);
    final lat2 = _degToRad(b.latitude);

    final h = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) *
            sin(dLon / 2) * sin(dLon / 2);

    return 2 * _earthRadius * atan2(sqrt(h), sqrt(1 - h));
  }
}