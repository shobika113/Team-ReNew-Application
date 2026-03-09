import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../services/stratergy_service.dart';
import '../services/telemetry_service.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _stt = stt.SpeechToText();

  final StrategyService strategyService;
  final TelemetryService telemetryService;

  bool _enabled = true; // 🔴 Voice ON / OFF

  VoiceService({
    required this.strategyService,
    required this.telemetryService,
  }) {
    _tts.setLanguage("en-US");
    _tts.setSpeechRate(0.45);
    _tts.setPitch(1.0);
  }

  // ============================
  // DRIVER CONTROL
  // ============================
  void enable() => _enabled = true;

  void disable() async {
    _enabled = false;
    await _tts.stop();
    await _stt.stop();
  }

  bool get isEnabled => _enabled;

  // ============================
  // SPEECH → TEXT
  // ============================
  Future<String?> listen() async {
    if (!_enabled) return null;

    final available = await _stt.initialize();
    if (!available) return null;

    String result = "";

    await _stt.listen(
      onResult: (val) {
        result = val.recognizedWords.toLowerCase();
      },
      listenFor: const Duration(seconds: 4),
      pauseFor: const Duration(seconds: 2),
    );

    await Future.delayed(const Duration(seconds: 4));
    await _stt.stop();

    return result.isEmpty ? null : result;
  }

  // ============================
  // CORE LOGIC (INTELLIGENCE)
  // ============================
  Future<void> processCommand({
    required double lat,
    required double lon,
    required double trackDistance,
  }) async {
    if (!_enabled) return;

    final command = await listen();
    if (command == null) return;

    // Current telemetry
    final speed = telemetryService.speed;
    final power = telemetryService.power;

    // Current strategy segment
    final seg = strategyService.getSegmentByDistance(trackDistance);

    if (seg == null) {
      await speak("Strategy not available for this section.");
      return;
    }

    // ============================
    // COMMAND PARSING (RULE-BASED)
    // ============================

    if (command.contains("segment")) {
      await speak("You are in segment ${seg["seg"]}.");
    }

    else if (command.contains("speed")) {
      await speak(
        "Target speed is ${seg["v_out_kmh"]} kilometers per hour.",
      );
    }

    else if (command.contains("power")) {
      await speak(
        "Power limit is ${seg["power_w"]} watts.",
      );
    }

    else if (command.contains("strategy")) {
      await speak(
        "Maintain ${seg["v_out_kmh"]} kilometers per hour with controlled throttle.",
      );
    }

    else if (command.contains("status")) {
      await speak(
        "Current speed is $speed kilometers per hour. Power usage is $power watts.",
      );
    }

    else {
      // ❌ Ignore unrelated talk (team communication)
      return;
    }
  }

  // ============================
  // TEXT → SPEECH
  // ============================
  Future<void> speak(String text) async {
    if (!_enabled) return;

    await _tts.stop();
    await _tts.speak(text);
  }
}
