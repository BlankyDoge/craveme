import 'package:flutter/material.dart';

import '../../models/recipe_model.dart';
import '../../services/tasty_api_service.dart';
import '../../services/firestore_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final TastyApiService _apiService = TastyApiService();
  final FirestoreService _firestoreService = FirestoreService();

  RecipeModel? _recipe;
  bool _isLoading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadRecipeDetails();
    _checkIfFavorite();
  }

  Future<void> _loadRecipeDetails() async {
    try {
      final recipe = await _apiService.fetchRecipeDetail(widget.recipeId);
      if (!mounted) return;
      setState(() {
        _recipe = recipe;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      // Handle error, e.g., show a snackbar
    }
  }

  Future<void> _checkIfFavorite() async {
    final isFav = await _firestoreService.isFavorite(widget.recipeId);
    if (!mounted) return;
    setState(() {
      _isFavorite = isFav;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_recipe == null) return;

    setState(() {
      _isFavorite = !_isFavorite;
    });

    try {
      if (_isFavorite) {
        await _firestoreService.addFavorite(_recipe!);
      } else {
        await _firestoreService.removeFavorite(widget.recipeId);
      }
    } catch (e) {
      // Revert state if Firebase operation fails
      setState(() {
        _isFavorite = !_isFavorite;
      });
      // Optionally, show an error message
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_recipe?.name ?? 'Loading...'),
        actions: [
          if (_recipe != null)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : null,
              ),
              onPressed: _toggleFavorite,
              tooltip: 'Toggle Favorite',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_recipe == null) {
      return const Center(child: Text('Recipe not found.'));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.network(_recipe!.imageUrl, fit: BoxFit.cover, height: 250),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _recipe!.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text('Total Time: ${_recipe!.totalTime} min'),
                const SizedBox(height: 16),
                const Text(
                  'Ingredients',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_recipe!.ingredients.join('\n')),
                const SizedBox(height: 16),
                const Text(
                  'Instructions',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_recipe!.steps.join('\n\n')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
