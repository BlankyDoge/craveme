import 'package:flutter/material.dart';
import '../models/recipe_model.dart';

class FavoritesProvider with ChangeNotifier {
  final List<RecipeModel> _favoriteRecipes = [];

  List<RecipeModel> get favoriteRecipes => _favoriteRecipes;

  bool isFavorite(RecipeModel recipe) {
    return _favoriteRecipes.contains(recipe);
  }

  void toggleFavorite(RecipeModel recipe) {
    if (isFavorite(recipe)) {
      _favoriteRecipes.remove(recipe);
    } else {
      _favoriteRecipes.add(recipe);
    }
    notifyListeners();
  }
}
