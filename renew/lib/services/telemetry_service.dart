import 'dart:async';
import 'package:flutter/material.dart';
import '../models/telemetry_data.dart';

class TelemetryService extends ChangeNotifier {
  static final TelemetryService instance = TelemetryService._();

  TelemetryService._();
  TelemetryData _currentData = TelemetryData( // Initial mock data
    fuelCellVoltage: 0,
    superCapVoltage: 0,
    current:0,
    batteryVoltage: 0,
    acceleration: 0.8,
    slope:0.5,
    speed: 30,
    lapCount: 2,
    latitude: 0,
    longitude: 0,
    heading: 0,
    timestamp: DateTime.now(),
  );
  bool _isConnected = true;
  bool _isPolling = false;
  Timer? _pollingTimer;
  int _lapCount = 2;
  double _lapDistance = 0;
  List<double> _lapProgress = [0.0, 0.0, 0.0, 0.0];

// -------------------- TELEMETRY --------------------
double speed = 30;
double acceleration = 0.8;
double slope = 0.5;

double batteryVoltage = 0;
double current = 0;
double power = 0;


  TelemetryData get currentData => _currentData;
  bool get isConnected => _isConnected;
  bool get isPolling => _isPolling;
  int get lapCount => _lapCount;
  List<double> get lapProgress => _lapProgress;
  Duration? get currentLapTime => null;

  TelemetryData snapshot() {
    return _currentData;
  }

  // Start generating mock data
  void startPolling({int intervalMs = 500}) {
    if (_isPolling) return;

    _isPolling = true;

    // Timer that calls _updateMockData every 500ms
    _pollingTimer = Timer.periodic(
      Duration(milliseconds: intervalMs),
      (timer) => _updateMockData(), // This generates new mock data
    );

    print('Started mock polling every ${intervalMs}ms');
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _isPolling = false;
    print('Stopped polling');
    notifyListeners();
  }

  // 🔥 THIS IS THE MOCK DATA GENERATOR 🔥
  void _updateMockData() {
    final now = DateTime.now();
    final seconds = now.second;
    final milliseconds = now.millisecond;

    // Simulate lap progress
    _lapDistance += 0.001;
    if (_lapDistance >= 1.0) {
      _lapDistance = 0.0;
      if (_lapCount < 4) {
        _lapCount++;
        _lapProgress[_lapCount - 1] = 1.0;
      }
    }

    if (_lapCount < 4) {
      _lapProgress[_lapCount] = _lapDistance;
    }

    // 🎯 GENERATE REALISTIC-LOOKING MOCK DATA 🎯
    _currentData = TelemetryData(
      // Fuel Cell: varies between 30.0-33.0V based on seconds
      fuelCellVoltage: 30.0 + (seconds % 60) * 0.05,
      current: 1.0 + (seconds % 10) * 0.1,
      batteryVoltage: 12.0 + (seconds % 20) * 0.1,
      lapCount: _lapCount,
      // SuperCap: varies between 10.0-12.0V
      superCapVoltage: 10.0 + (seconds % 20) * 0.1,
      acceleration :1+(seconds%20)*0.5,
      slope:2+(seconds%20)+5,
      // Speed: varies between 40.0-55.0 km/h
      speed: 40.0 + (seconds % 30) * 0.5,

      // GPS: small random variations
      latitude: 25.48842018 + (milliseconds % 1000 - 500) * 0.000001,
      longitude: 51.45017025 + (milliseconds % 1000 - 500) * 0.000001,

      // Heading: rotates 360° every minute
      heading: (seconds * 6.0) % 360.0,

      timestamp: now,
    );

    // Notify all widgets to update
    notifyListeners();
  }

  // For testing: manually trigger lap completion
  void triggerLap() {
    if (_lapCount < 4) {
      _lapCount++;
      _lapDistance = 0.0;
      if (_lapCount <= 4) {
        _lapProgress[_lapCount - 1] = 1.0;
      }
      notifyListeners();
    }
  }

  void resetLaps() {
    _lapCount = 0;
    _lapDistance = 0.0;
    _lapProgress = [0.0, 0.0, 0.0, 0.0];
    notifyListeners();
  }

  Future<bool> connect() async {
    await Future.delayed(const Duration(seconds: 1));
    _isConnected = true;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
