import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  // Apni NAYI Gemini API Key yahan paste karein
  static const String _apiKey =
      'AQ.Ab8RN6I0mPOuuarqpFWZasbuYEwPx0TM-WuoxZoxIyaIdY_0zg';
  Future<String> sendMessage(String userMessage) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=$_apiKey',
    );

    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "contents": [
              {
                "parts": [
                  {
                    "text":
                        "You are an AI Support Assistant for a Ride-Sharing app. Assist the user concisely and politely: $userMessage"
                  }
                ]
              }
            ]
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return data['candidates'][0]['content']['parts'][0]['text'];
        } else if (response.statusCode == 503 && attempt < 2) {
          // Server busy hai, thoda wait karke dobara try karo
          await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
          continue;
        } else {
          final data = jsonDecode(response.body);
          return "API Error (${response.statusCode}): ${data['error']['message']}";
        }
      } catch (e) {
        if (attempt == 2) return "Network Error: $e";
      }
    }
    return "Server is busy, please try again.";
  }
}
