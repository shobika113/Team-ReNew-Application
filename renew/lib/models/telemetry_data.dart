class TelemetryData {
  final double fuelCellVoltage;
  final double superCapVoltage;
  final double speed;
  final double latitude;
  final double longitude;
  final double batteryVoltage;
  final double current;
  final double heading;
  final DateTime timestamp;
  final double acceleration;
  final int lapCount;
  final double slope;

  TelemetryData({
    required this.fuelCellVoltage,
    required this.superCapVoltage,
    required this.acceleration,
    required this.slope,
    required this.speed,
    required this.latitude,
    required this.longitude,
    required this.batteryVoltage,
    required this.current,
    required this.lapCount,
    required this.heading,
    required this.timestamp,
  });

  factory TelemetryData.fromInflux(Map<String, dynamic> row) {
    final double voltage = (row["battery_V"] ?? 0).toDouble();
    final double current = (row["current_A"] ?? 0).toDouble();

    return TelemetryData(
      // Map Influx fields → your domain names
      fuelCellVoltage: voltage,        // adjust later if separated
      superCapVoltage: voltage,   
      acceleration: (row["accel_ms2"] ?? 0).toDouble(),
      slope: (row["slope_deg"] ?? 0).toDouble(),
      batteryVoltage: voltage,
      current: current,      // adjust later if separated
      speed: (row["speed_kmh"] ?? 0).toDouble(),
      lapCount: (row["lap_count"] ?? 0).toInt(),
      latitude: (row["latitude"] ?? 0).toDouble(),
      longitude: (row["longitude"] ?? 0).toDouble(),
      heading: (row["heading"] ?? 0).toDouble(),


      // Already parsed in InfluxService
      timestamp: row["time"] is DateTime
          ? row["time"]
          : DateTime.parse(row["time"].toString()),
    );
  }
}
