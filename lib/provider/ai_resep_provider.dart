import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

final aiResepProvider = StateNotifierProvider<AiResepNotifier, List<String>>(
  (ref) => AiResepNotifier(),
);

class AiResepNotifier extends StateNotifier<List<String>> {
  AiResepNotifier() : super([]);

  Future<void> generateResep(String bahan) async {
    if (bahan.isEmpty) {
      state = ['Bahan tidak boleh kosong'];
      return;
    }

    state = ['Sedang membuat resep...'];

    final apiKey = dotenv.env['GEMINI_API_KEY'];

    try {
      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": "Buatkan resep masakan sederhana dari bahan: $bahan"},
              ],
            },
          ],
        }),
      );

      if (response.statusCode != 200) {
        state = [response.body];
        return;
      }

      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];

      final List<String> lines = [];

      for (final line in text.split('\n')) {
        if (line.trim().isNotEmpty) {
          lines.add(line);
        }
      }

      state = lines;
    } catch (e) {
      state = [e.toString()];
    }
  }

  void clear() {
    state = [];
  }
}
