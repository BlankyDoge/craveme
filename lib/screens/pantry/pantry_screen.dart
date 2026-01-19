import 'package:flutter/material.dart';

import '../../models/recipe_model.dart';
import '../../services/tasty_api_service.dart';
import '../recipe/recipe_detail_screen.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final TextEditingController _ingredientsController = TextEditingController();
  final TastyApiService _apiService = TastyApiService();

  List<RecipeModel> _recipes = [];
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _findRecipes() async {
    final query = _ingredientsController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _recipes = []; // Clear previous results
    });

    try {
      final results = await _apiService.searchRecipes(query);
      if (!mounted) return;

      setState(() {
        _recipes = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Failed to find recipes. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _ingredientsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // INPUT INGREDIENTS & SEARCH BUTTON
          TextField(
            controller: _ingredientsController,
            decoration: const InputDecoration(
              hintText: 'chicken, onion, garlic...',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (_) => _findRecipes(),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _findRecipes,
            child: const Text('Find Recipes'),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),

          // RESULTS
          Expanded(
            child: _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    if (_recipes.isEmpty) {
      return const Center(
        child: Text(
          'Found recipes will appear here.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: _recipes.length,
      itemBuilder: (context, index) {
        final recipe = _recipes[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                recipe.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.restaurant_menu),
                ),
              ),
            ),
            title: Text(recipe.name, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${recipe.totalTime} min',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecipeDetailScreen(recipeId: recipe.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
