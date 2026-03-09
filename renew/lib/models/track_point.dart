class TrackPoint {
  final int id;
  final double latitude;
  final double longitude;
  final double altitude;
  final double distance;

  TrackPoint({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.distance,
  });

  factory TrackPoint.fromCsv(List<dynamic> row) {
    return TrackPoint(
      id: int.parse(row[0].toString()),
      latitude: double.parse(row[1].toString()),
      longitude: double.parse(row[2].toString()),
      altitude: double.parse(row[3].toString()),
      distance: double.parse(row[4].toString()),
    );
  }
}
