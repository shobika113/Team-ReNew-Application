import 'dart:ui';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math';

class DeviationService {
  static double distanceToPolyline(LatLng point, List<LatLng> line) {
    double minDist = double.infinity;

    for (int i = 0; i < line.length - 1; i++) {
      final d = _distanceToSegment(point, line[i], line[i + 1]);
      if (d < minDist) minDist = d;
    }
    return minDist;
  }

  static double _distanceToSegment(LatLng p, LatLng v, LatLng w) {
    final pv = _toXY(p);
    final vxy = _toXY(v);
    final wxy = _toXY(w);

    final l2 = pow(wxy.dx - vxy.dx, 2) + pow(wxy.dy - vxy.dy, 2);

    if (l2 == 0) return (pv - vxy).distance;

    double t =
        ((pv.dx - vxy.dx) * (wxy.dx - vxy.dx) +
            (pv.dy - vxy.dy) * (wxy.dy - vxy.dy)) /
        l2;

    t = t.clamp(0.0, 1.0);

    final proj = Offset(
      vxy.dx + t * (wxy.dx - vxy.dx),
      vxy.dy + t * (wxy.dy - vxy.dy),
    );

    return (pv - proj).distance;
  }

  static Offset _toXY(LatLng p) {
    const scale = 111320.0;
    return Offset(
      p.longitude * scale * cos(p.latitude * pi / 180),
      p.latitude * scale,
    );
  }
}
