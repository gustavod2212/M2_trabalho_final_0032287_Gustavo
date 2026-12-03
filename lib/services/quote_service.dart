import 'dart:convert';

import 'package:http/http.dart' as http;

class QuoteService {
  Future<String> getDailyQuote() async {
    final url = Uri.parse('https://zenquotes.io/api/random');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Erro ao consultar a frase.');
      }

      final data = jsonDecode(response.body);

      if (data is! List || data.isEmpty) {
        throw Exception('Resposta inválida da API.');
      }

      return data[0]['q']?.toString() ??
          'O futuro começa com as escolhas de hoje.';
    } catch (_) {
      return 'O futuro começa com as escolhas de hoje.';
    }
  }
}
