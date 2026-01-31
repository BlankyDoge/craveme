import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/recipe_model.dart';

class TastyApiService {
  static const String _baseHost = 'tasty.p.rapidapi.com';

  static const String _apiKey =
      '88628bd32cmsh3ac16ab517ce631p16640fjsn95806dca0ad1';

  static const Map<String, String> _headers = {
    'x-rapidapi-key': _apiKey,
    'x-rapidapi-host': _baseHost,
  };

  /// LIST RESEP (HOME)
  Future<List<RecipeModel>> fetchRecipes() async {
    final uri = Uri.https(_baseHost, '/recipes/list', {
      'from': '0',
      'size': '20',
      'tags': 'under_30_minutes',
    });

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load recipes');
    }

    final Map<String, dynamic> jsonData = json.decode(response.body);

    final List results = jsonData['results'] ?? [];

    return results.map((item) => RecipeModel.fromJson(item)).toList();
  }

  /// 📄 DETAIL RESEP (DETAIL SCREEN)
  Future<RecipeModel> fetchRecipeDetail(int recipeId) async {
    final uri = Uri.https(_baseHost, '/recipes/get-more-info', {
      'id': recipeId.toString(),
    });

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load recipe detail');
    }

    final Map<String, dynamic> jsonData = json.decode(response.body);

    return RecipeModel.fromJson(jsonData);
  }

  /// 🍳 CARI RESEP (PANTRY SCREEN)
  Future<List<RecipeModel>> searchRecipes(String query) async {
    final uri = Uri.https(_baseHost, '/recipes/list', {
      'from': '0',
      'size': '20',
      'q': query,
    });

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to search recipes');
    }

    final Map<String, dynamic> jsonData = json.decode(response.body);

    final List results = jsonData['results'] ?? [];

    return results.map((item) => RecipeModel.fromJson(item)).toList();
  }
}
