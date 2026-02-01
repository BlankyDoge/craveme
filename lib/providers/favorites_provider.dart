import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe_model.dart';
import '../services/firestore_service.dart';
import 'notification_provider.dart';

class FavoritesProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<RecipeModel> _favoriteRecipes = [];
  bool _isLoading = true;

  FavoritesProvider() {
    _loadFavorites();
  }

  List<RecipeModel> get favoriteRecipes => _favoriteRecipes;
  bool get isLoading => _isLoading;

  Future<void> _loadFavorites() async {
    _firestoreService.getFavoriteRecipes().listen((recipes) {
      _favoriteRecipes = recipes;
      _isLoading = false;
      notifyListeners();
    });
  }

  bool isFavorite(RecipeModel recipe) {
    return _favoriteRecipes.any((fav) => fav.id == recipe.id);
  }

  Future<void> toggleFavorite(BuildContext context, RecipeModel recipe) async {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    if (isFavorite(recipe)) {
      _favoriteRecipes.removeWhere((fav) => fav.id == recipe.id);
      await _firestoreService.removeFavorite(recipe.id);
      notificationProvider.addNotification(
        'Removed from Favorites',
        '${recipe.name} has been removed from your favorites.',
      );
    } else {
      _favoriteRecipes.add(recipe);
      await _firestoreService.addFavorite(recipe);
      notificationProvider.addNotification(
        'Added to Favorites',
        '${recipe.name} has been added to your favorites.',
      );
    }
    notifyListeners();
  }
}
