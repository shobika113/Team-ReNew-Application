import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/telemetry_data.dart';

class InfluxService {
  // ---------------- CONFIG ----------------
  static const String baseUrl =
      "https://us-east-1-1.aws.cloud2.influxdata.com";

  static const String org = "Telemetry";
  static const String bucket = "esp32";

  static const String token =
      "nsCH-I75Kzp3EIpwbJQ7oJNwabDm522QHjcRnI9BdwuFYTmxEqFWMZl4QachpJFNHyvmYoXZo2Ik-L1jC-dwTA==";

  // ---------------- FETCH LATEST ----------------
  static Future<TelemetryData?> fetchLatestTelemetry() async {
    const flux = '''
from(bucket: "esp32")
  |> range(start: -5m)
  |> filter(fn: (r) => r._measurement == "vehicle_data")
  |> filter(fn: (r) =>
    r._field == "speed_kmh" or
    r._field == "current_A" or
    r._field == "battery_V" or
    r._field == "power_W" or
    r._field == "lap_time_s" or
    r._field == "lap_count" or
    r._field == "accel_ms2" or
    r._field == "slope_deg"
  )
  |> pivot(
      rowKey: ["_time"],
      columnKey: ["_field"],
      valueColumn: "_value"
  )
  |> sort(columns: ["_time"], desc: true)
  |> limit(n: 1)
''';

    final response = await http.post(
      Uri.parse("$baseUrl/api/v2/query?org=$org"),
      headers: {
        "Authorization": "Token $token",
        "Content-Type": "application/vnd.flux",
        "Accept": "application/csv",
      },
      body: flux,
    );

    // ---------------- DEBUG ----------------
    print("========== INFLUX RAW RESPONSE ==========");
    print("STATUS CODE: ${response.statusCode}");
    print(response.body);
    print("=========================================");

    if (response.statusCode != 200) {
      throw Exception("Influx error: ${response.body}");
    }

    final row = _parseCsv(response.body);
    if (row.isEmpty) return null;
    print("PARSED ROW = $row");

    return TelemetryData.fromInflux(row);
  }

  // ---------------- CSV PARSER ----------------
  static Map<String, dynamic> _parseCsv(String csv) {
    final lines = const LineSplitter().convert(csv);

    List<String>? header;
    final Map<String, dynamic> row = {};

    for (final line in lines) {
      if (line.startsWith('#') || line.trim().isEmpty) continue;

      // First non-comment line = header
      if (header == null) {
        header = line.split(',');
        continue;
      }

      final values = line.split(',');
      if (values.length != header.length) continue;

      for (int i = 0; i < header.length; i++) {
        final key = header[i];
        final value = values[i];

        if (key == "_time") {
          row["time"] = DateTime.parse(value).toLocal();
        }

        // ---- ONLY ALLOW TELEMETRY FIELDS ----
        else if (key == "speed_kmh" ||
                 key == "accel_ms2" ||
                 key == "slope_deg" ||
                 key == "latitude" ||
                 key == "longitude" ||
                 key == "battery_V" ||
                 key == "lap_count") {
          row[key] = double.tryParse(value) ?? 0.0;
        }
      }

      break; // only latest row
    }

    return row;
  }
}
