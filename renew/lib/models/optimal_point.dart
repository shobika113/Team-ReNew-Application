class OptimalPoint {
  final double s; // Distance along track
  final double dSmooth; // Smoothed lateral position
  final double eSmooth; // Easting smoothed
  final double nSmooth; // Northing smoothed
  final double vSmooth; // Optimal speed
  final double dvds; // Acceleration
  final double aContinuous; // Continuous acceleration

  OptimalPoint({
    required this.s,
    required this.dSmooth,
    required this.eSmooth,
    required this.nSmooth,
    required this.vSmooth,
    required this.dvds,
    required this.aContinuous,
  });

  factory OptimalPoint.fromCsv(List<dynamic> row) {
    return OptimalPoint(
      s: double.parse(row[0].toString()),
      dSmooth: double.parse(row[2].toString()),
      eSmooth: double.parse(row[5].toString()),
      nSmooth: double.parse(row[6].toString()),
      vSmooth: double.parse(row[8].toString()),
      dvds: double.parse(row[9].toString()),
      aContinuous: double.parse(row[10].toString()),
    );
  }
}
