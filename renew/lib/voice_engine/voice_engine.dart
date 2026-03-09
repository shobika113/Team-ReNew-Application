import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceEngine {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  static const String _apiKey = "AIzaSyBohxq0aSVhvZEyUWmluzaGfPhkEyksUtY";
  static const String _endpoint =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey";

  bool _isListening = false;
  bool _engineReady = false;
  bool _assistantEnabled = false; // ✅ NEW

  final bool _raceMode = true;

  late Map<String, dynamic> Function() _contextBuilder;

  // ================= INIT =================
  Future<void> init() async {
    final available = await _stt.initialize(
      onStatus: (status) => print("🎤 STT => $status"),
      onError: (error) {
        print("❌ STT ERROR => $error");
        _isListening = false;
      },
    );

    if (!available) return;

    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.setSharedInstance(true);

    _engineReady = true;
  }

  // ================= PUBLIC CONTROLS =================

  /// ▶ START voice assistant
  void start({
    required Map<String, dynamic> Function() raceContextBuilder,
  }) {
    if (!_engineReady) return;

    _assistantEnabled = true;
    _contextBuilder = raceContextBuilder;
    _restartListening();
  }

  /// ⏹ STOP voice assistant (driver talking to team)
  Future<void> stop() async {
    _assistantEnabled = false;
    _isListening = false;
    await _stt.stop();
    await _tts.stop();
  }

  bool get isRunning => _assistantEnabled;

  // ================= LISTEN LOOP =================
  void _restartListening() {
    if (!_assistantEnabled || _isListening || !_engineReady) return;

    _isListening = true;

    _stt.listen(
      listenMode: ListenMode.dictation,
      pauseFor: const Duration(seconds: 3),
      listenFor: const Duration(seconds: 12),
      localeId: "en_US",
      partialResults: false,
      onResult: (result) async {
        

        _isListening = false;

        final text = result.recognizedWords.trim();
     
        if (text.isEmpty) {
          _cooldownRestart();
          return;
        }
        
        print("🗣 DRIVER: $text");

        final reply = await answerDriver(
          userQuery: text,
          raceContext: _contextBuilder(),
        );

        await speak(reply);
        _cooldownRestart();
      },
    );
  }

  void _cooldownRestart() {
    if (!_assistantEnabled) return;
    Future.delayed(const Duration(milliseconds: 700), _restartListening);
  }

  // ================= SPEAK =================
  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }
    // Add this in voice_engine.dart before passing to answerDriver

  // =========================================================
  // ================= DRIVER ANSWER ENGINE ==================
  // =========================================================

  Future<String> answerDriver({
    required String userQuery,
    required Map<String, dynamic> raceContext,
  }) async {
    final q = userQuery.toLowerCase().trim();
    
    print("Race Context: $raceContext");
    // 🟥 RACE MODE (STRICT)
    if (_raceMode) {
      // 1️⃣ STRATEGY QUESTIONS
      final strategyReply = _answerFromStrategy(q, raceContext);
      if (strategyReply != null) {
        return _oneLine(strategyReply);
      }

      // 2️⃣ TELEMETRY QUESTIONS
      final telemetryReply =
          _answerFromTelemetry(q, raceContext);
      if (telemetryReply != null) {
        return _oneLine(telemetryReply);
      }

      // 3️⃣ BLOCK EVERYTHING ELSE
      if (_isTelemetryQuestion(q) || q.contains("strategy")) {
        return "That information is not available right now.";
      }

      return "Focus on driving.";
    }

    // 🟦 NON-RACE MODE
    return _oneLine(await _askGemini(q));
  }

  // ================= STRATEGY ANSWERS =================
  String? _answerFromStrategy(
      String q, Map<String, dynamic> ctx) {
    final seg = ctx["strategy_segment"];
    if (seg == null) return null;

    if (q.contains("strategy") || q.contains("power")) {
      return "Target power is ${seg["power_w"]} watts in this segment.";
    }

    if (q.contains("speed")) {
      return "Maintain speed between ${seg["v_in_kmh"]} and ${seg["v_out_kmh"]} kilometers per hour.";
    }

    if (q.contains("segment")) {
      return "You are in strategy segment ${seg["seg"]}.";
    }

    return null;
  }

  // ================= TELEMETRY =================
  String? _answerFromTelemetry(
      String q, Map<String, dynamic> ctx) {
    if (q.contains("speed") && ctx["speed_kmph"] != null) {
      return "Current speed is ${ctx["speed_kmph"]} kilometers per hour.";
    }
    if (q.contains("lap") && ctx["lap"] != null) {
      return "You are on lap ${ctx["lap"]}.";
    }
    if (q.contains("time") && ctx["time_left_sec"] != null) {
      return "Time remaining is ${ctx["time_left_sec"]} seconds.";
    }
    return null;
  }

  bool _isTelemetryQuestion(String q) {
    return q.contains("speed") ||
        q.contains("voltage") ||
        q.contains("lap") ||
        q.contains("time") ||
        q.contains("battery");
  }

  String _oneLine(String text) {
    final clean = text.replaceAll('\n', ' ').trim();
    final dot = clean.indexOf('.');
    return dot != -1 ? clean.substring(0, dot + 1) : clean;
  }

  // ================= GEMINI (NON-RACE ONLY) =================
  Future<String> _askGemini(String query) async {
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "role": "user",
            "parts": [
              {
                "text":
                    "Answer in one sentence. Driver asked: $query"
              }
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      return "I couldn't respond just now.";
    }

    final decoded = jsonDecode(response.body);
    return decoded["candidates"][0]["content"]["parts"][0]["text"]
        .toString()
        .trim();
  }
}
