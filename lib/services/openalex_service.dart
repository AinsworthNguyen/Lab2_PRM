import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/publication.dart';

class OpenAlexService {
  static const String _baseUrl = 'https://api.openalex.org/works';
  static const String _apiKey = 'SndUhYLMU9F23di8XUzftM';

  Future<List<Publication>> searchPublications(String topic) async {
    try {
      // Building the URI
      // filter=title.search: queries the topic specifically in the title for better relevance
      // sort: sorts the results by citation count descending
      // api_key: authenticates the request with the provided API key
      final uri = Uri.parse('$_baseUrl?filter=title.search:${Uri.encodeComponent(topic)}&sort=cited_by_count:desc&api_key=$_apiKey');
      
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        
        return results.map((json) => Publication.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load publications. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching publications: $e');
    }
  }
}
