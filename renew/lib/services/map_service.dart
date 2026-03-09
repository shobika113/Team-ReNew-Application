import 'package:flutter/services.dart' show rootBundle;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';

class MapService {
  static Future<Set<Polyline>> loadTrackPolylines(String assetPath) async {
    final rawData = await rootBundle.loadString(assetPath);
    final csvTable = const CsvToListConverter(
      fieldDelimiter: ',',
      eol: '\n',
    ).convert(rawData);
    print("CSV rows: ${csvTable.length}");
    final List<LatLng> points = [];

    for (int i = 1; i < csvTable.length; i++) {
      final row = csvTable[i];

      final lat = double.tryParse(row[0].toString());
      final lng = double.tryParse(row[1].toString());

      if (lat == null || lng == null) continue;

      points.add(LatLng(lat, lng));
    }

    return {
      // OUTER BORDER (dark)      // OPTIMAL RACING LINE
      Polyline(
        polylineId: const PolylineId("optimal_line"),
        points: points,
        color: Colors.redAccent,
        width: 6,
        jointType: JointType.round,
        endCap: Cap.roundCap,
      ),
    };
  }
}
