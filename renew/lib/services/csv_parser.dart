import 'dart:async';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../models/track_point.dart';
import '../models/optimal_point.dart';

class CsvParser {
  // Parse track coordinates CSV
  Future<List<TrackPoint>> parseTrackCsv() async {
    final data = await rootBundle.loadString('C:\\ReNew_App\\renew\\assets\\data\\optimal_line.csv');
    final csvTable = const CsvToListConverter().convert(data);

    return csvTable.map((row) => TrackPoint.fromCsv(row)).toList();
  }

  // Parse optimal path CSV
  Future<List<OptimalPoint>> parseOptimalPathCsv() async {
    final data = await rootBundle.loadString(
      'C:\\ReNew_App\\renew\\assets\\data\\optimal_line.csv',
    );
    final csvTable = const CsvToListConverter().convert(data);

    // Skip header row
    final rows = csvTable.skip(1).toList();
    return rows.map((row) => OptimalPoint.fromCsv(row)).toList();
  }

  // Get optimal speed at a specific distance
  double getOptimalSpeed(List<OptimalPoint> optimalPath, double distance) {
    if (optimalPath.isEmpty) return 0.0;

    // Find closest point
    OptimalPoint closest = optimalPath.first;
    double minDiff = (closest.s - distance).abs();

    for (var point in optimalPath) {
      final diff = (point.s - distance).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closest = point;
      }
    }

    return closest.vSmooth;
  }

  // Calculate deviation from optimal line
  double calculateDeviation(
    double currentLat,
    double currentLng,
    List<TrackPoint> track,
    List<OptimalPoint> optimalPath,
  ) {
    // Simplified: Find nearest track point and get its optimal lateral position
    if (track.isEmpty || optimalPath.isEmpty) return 0.0;

    // For now, return mock deviation
    // You'll implement proper GPS coordinate comparison here
    return 0.4; // meters
  }
}
