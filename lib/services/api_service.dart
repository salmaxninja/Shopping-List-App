import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _url =
      'https://jsonplaceholder.typicode.com/todos?_limit=15';

  Future<List<String>> fetchSuggestions() async {
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map<String>((item) {
          final title = item['title'] as String;
          return title[0].toUpperCase() + title.substring(1);
        }).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
