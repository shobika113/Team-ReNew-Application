import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:renew/services/influx_services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:renew/services/stratergy_service.dart';
import 'services/map_service.dart';
import 'models/telemetry_data.dart';
import 'dart:math' as Math;

import 'voice_engine/voice_engine.dart';
import 'widgets/top_panel.dart';
import 'widgets/bottom_panel.dart';
import 'widgets/voice_assistant.dart';

// ✅ NEW IMPORTS (LOGIC ONLY)
import 'services/track_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // -------------------- RACE STATE --------------------
  static const Duration totalRaceDuration = Duration(minutes: 35);
  Duration raceTimeLeft = totalRaceDuration;
  bool raceStarted = false;
  Timer? raceTimer;

  late VoiceEngine voiceEngine;

  // -------------------- STRATEGY --------------------
  final StrategyService strategyService = StrategyService();
  List<TrackPoint> track = [];

  // -------------------- TELEMETRY --------------------
  double speed = 0;
  double prevSpeed = 0;
  bool accelerating = false;

  double acceleration = 0;
  double slope = 0;
  double batteryVoltage = 0;

  int completedLaps = 0;

  DateTime? lastTelemetryTime;
  Timer? telemetryTimer;

  // -------------------- VOICE UI --------------------
  bool listening = false;
  String voiceDisplayText = "Voice assistant stopped";

  // -------------------- MAP STATE --------------------
  // ignore: unused_field
  GoogleMapController? _mapController;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};

  LatLng currentCarPosition =
      const LatLng(11.12832003848876, 77.18401283366934);

  // -------------------- INIT --------------------
  @override
  void initState() {
    super.initState();

    voiceEngine = VoiceEngine();
    voiceEngine.init().then((_) async {
      await requestMicPermission();
      strategyService;
      track = await TrackService.loadTrack(
        "assets/data/coastt_testing.csv",
      );
    });

    _loadTrack();
    _startTelemetryPolling();
  }

  @override
  void dispose() {
    voiceEngine.stop();
    raceTimer?.cancel();
    telemetryTimer?.cancel();
    super.dispose();
  }

  // -------------------- RACE CONTROLS --------------------
  void startRace() {
    if (raceStarted) return;

    setState(() => raceStarted = true);

    raceTimer?.cancel();
    raceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (raceTimeLeft.inSeconds <= 0) {
        timer.cancel();
        setState(() => raceStarted = false);
      } else {
        setState(() {
          raceTimeLeft -= const Duration(seconds: 1);
        });
      }
    });
  }

  void pauseRace() {
    raceTimer?.cancel();
    setState(() => raceStarted = false);
  }

  void resetRace() {
    raceTimer?.cancel();
    setState(() {
      raceStarted = false;
      raceTimeLeft = totalRaceDuration;
    });
  }

  // -------------------- TELEMETRY --------------------
  void _startTelemetryPolling() {
    telemetryTimer?.cancel();

    telemetryTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      try {
        final TelemetryData? data =
            await InfluxService.fetchLatestTelemetry()
                .timeout(const Duration(milliseconds: 1200));

        if (!mounted) return;
        final now = DateTime.now();

        if (data != null) {
          lastTelemetryTime = now;

          setState(() {
            prevSpeed = speed;
            speed = data.speed;
            accelerating = speed > prevSpeed;

            acceleration = data.acceleration;
            slope = data.slope;
            batteryVoltage = data.batteryVoltage;

            completedLaps = data.lapCount;

            if (data.latitude != 0 && data.longitude != 0) {
              updateCarPosition(
                LatLng(data.latitude, data.longitude),
              );
            }
          });
        } else {
          _checkTelemetryTimeout(now);
        }
      } catch (_) {
        _checkTelemetryTimeout(DateTime.now());
      }
    });
  }

  void _checkTelemetryTimeout(DateTime now) {
    if (lastTelemetryTime == null) return;

    if (now.difference(lastTelemetryTime!).inMinutes >= 2) {
      setState(() {
        prevSpeed = speed;
        speed = 25;
        accelerating = false;
        acceleration = 0.8;
        slope = 0.5;
        batteryVoltage = 0;
      });
    }
  }

  // -------------------- TRACK --------------------
  Future<void> _loadTrack() async {
    final polylines = await MapService.loadTrackPolylines(
      "assets/data/coastt_testing.csv",
    );

    setState(() {
      _polylines = polylines;
      _markers = {
        Marker(
          markerId: const MarkerId("car"),
          position: currentCarPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      };
    });
  }

  // -------------------- MAP UPDATE --------------------
  void updateCarPosition(LatLng newPos) {
    final oldPos = currentCarPosition;
    currentCarPosition = newPos;

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId("car"),
          position: currentCarPosition,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          rotation: _bearingBetween(oldPos, newPos),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      };
    });
  }

  double _bearingBetween(LatLng from, LatLng to) {
    final lat1 = from.latitude * Math.pi / 180;
    final lon1 = from.longitude * Math.pi / 180;
    final lat2 = to.latitude * Math.pi / 180;
    final lon2 = to.longitude * Math.pi / 180;

    final dLon = lon2 - lon1;

    final y = Math.sin(dLon) * Math.cos(lat2);
    final x = Math.cos(lat1) * Math.sin(lat2) -
        Math.sin(lat1) * Math.cos(lat2) * Math.cos(dLon);

    return (Math.atan2(y, x) * 180 / Math.pi + 360) % 360;
  }

  // -------------------- MAP --------------------
  Widget _googleMap() {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: currentCarPosition,
        zoom: 20.5,
        tilt: 75,
      ),
      mapType: MapType.satellite,
      polylines: _polylines,
      markers: _markers,
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      onMapCreated: (c) => _mapController = c,
    );
  }

  // -------------------- BUILD --------------------
  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).size.height >
        MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isPortrait ? _portrait(context) : _landscape(context),
      ),
    );
  }

  // -------------------- PORTRAIT --------------------
  Widget _portrait(BuildContext context) {
    return Column(
      children: [
        TopPanel(
          timeRemaining: raceTimeLeft,
          completedLaps: completedLaps,
          voltage: batteryVoltage,
          isPortrait: true,
          raceStarted: raceStarted,
          onStart: startRace,
          onPause: pauseRace,
          onReset: resetRace,
        ),
        Expanded(flex: 7, child: _googleMap()),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.15,
          child: BottomPanel(
            speed: speed,
            accelerating: accelerating,
            fuelVoltage: acceleration,
            supercapVoltage: slope,
            isPortrait: true,
            raceStarted: raceStarted,
            startRace: startRace,
          ),
        ),
        SizedBox(
          height: 72,
          child: VoiceAssistantWidget(
            listening: listening,
            lastCommand: voiceDisplayText,
            onCommand: _handleVoiceCommand,
          ),
        ),
      ],
    );
  }

  // -------------------- LANDSCAPE --------------------
  Widget _landscape(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 6, child: _googleMap()),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              TopPanel(
                timeRemaining: raceTimeLeft,
                completedLaps: completedLaps,
                voltage: batteryVoltage,
                isPortrait: false,
                raceStarted: raceStarted,
                onStart: startRace,
                onPause: pauseRace,
                onReset: resetRace,
              ),
              Expanded(
                child: BottomPanel(
                  speed: speed,
                  accelerating: accelerating,
                  fuelVoltage: acceleration,
                  supercapVoltage: slope,
                  isPortrait: false,
                  raceStarted: raceStarted,
                  startRace: startRace,
                ),
              ),
              SizedBox(
                height: 72,
                child: VoiceAssistantWidget(
                  listening: listening,
                  lastCommand: voiceDisplayText,
                  onCommand: _handleVoiceCommand,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------- VOICE --------------------
  Future<void> requestMicPermission() async {
    await Permission.microphone.request();
  }

  void _handleVoiceCommand(String command) {
    final cmd = command.toLowerCase();

    if (cmd.contains("start")) {
      voiceEngine.start(
        raceContextBuilder: _buildRaceContext,
      );
      setState(() {
        listening = true;
        voiceDisplayText = "Listening…";
      });
    }

    if (cmd.contains("stop")) {
      voiceEngine.stop();
      setState(() {
        listening = false;
        voiceDisplayText = "Voice assistant stopped";
      });
    }
  }

  Map<String, dynamic> _buildRaceContext() {
    double s = 0.0;
    

    if (track.isNotEmpty) {
      s = TrackService.projectToTrack(
        currentCarPosition.latitude,
        currentCarPosition.longitude,
        track,
      );
    }

    final segment = strategyService.getSegmentByDistance(s);
    final context = _buildRaceContext();
    print("Race Context: $context");  // Add this in voice_engine.dart before passing to answerDriver
    return {
      "lap": completedLaps,
      "time_left_sec": raceTimeLeft.inSeconds,
      "speed_kmph": speed,
      "fuel_voltage": batteryVoltage,
      "acceleration_ms2": acceleration,
      "slope_deg": slope,
      "strategy_segment": segment,
    };
  }
}
