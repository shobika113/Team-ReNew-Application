import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // 🔑 Gemini 2.5 Flash endpoint
  static const String _apiKey = "AIzaSyDo2knaYQCMFw_vkMJyFvJYEUbBnX8cshM";
  static const String _endpoint =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey";

  // 🧠 Vehicle-centric system identity
  static const String _racePrompt = """
You are THIMI, the race engineer voice assistant for Team ReNew’s prototype vehicle.

Competition: Shell Eco-marathon
Vehicle goal: Maximum energy efficiency
Driving style: Smooth, minimal braking

Rules:
- Use ONLY the provided race data
- Answer in ONE short sentence
- No questions
- No explanations unless asked
- Calm, command-like tone
- If the question is not race-related, say:
  "I can only answer race-related questions."
""";

  /// Main Gemini call
  Future<String> processVoiceQuery({
    required String query,
    required Map<String, dynamic> telemetry,
  }) async {
    final prompt = """
$_racePrompt

Live race data:
${jsonEncode(telemetry)}

Driver question:
$query
""";

    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "role": "user",
              "parts": [
                {"text": prompt}
              ]
            }
          ],
          "generationConfig": {
            "temperature": 0.2,
            "maxOutputTokens": 60
          }
        }),
      );

      if (response.statusCode != 200) {
        return "Unable to respond right now.";
      }

      final data = jsonDecode(response.body);

      return data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"]
          ?? "No response available.";

    } catch (e) {
      return "Voice system error.";
    }
  }
}
