import 'dart:convert';


class StrategyService {
  List<Map<String, dynamic>>? _segments;

  Future<void> loadFromJson(String jsonStr) async {
    final decoded = jsonDecode(jsonStr);
    final rawSegments = List<Map<String, dynamic>>.from(decoded["segments"]);

    double cumulativeS = 0.0;

    _segments = rawSegments.map((seg) {
      final length = (seg["length_m"] as num).toDouble();

      final newSeg = Map<String, dynamic>.from(seg);
      newSeg["s_start"] = cumulativeS;
      newSeg["s_end"] = cumulativeS + length;

      cumulativeS += length;
      return newSeg;
    }).toList();

    
  }

  Map<String, dynamic>? getSegmentByDistance(double s) {
    if (_segments == null) return null;

    for (final seg in _segments!) {
      final sStart = seg["s_start"] as double;
      final sEnd = seg["s_end"] as double;

      if (s >= sStart && s < sEnd) {
        return seg;
      }
    }
    return null;
  }
}
