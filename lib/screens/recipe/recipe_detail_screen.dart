import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/recipe_model.dart';
import '../../providers/favorites_provider.dart';
import '../../services/tasty_api_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final RecipeModel recipe; // Change to take the full recipe object

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  // final TastyApiService _apiService = TastyApiService();

  late RecipeModel _recipe; // No longer needs to be nullable
  bool _isLoading = true;
  int _selectedTabIndex = 0; // 0 for Ingredients, 1 for Instructions

  @override
  void initState() {
    super.initState();
    // _loadRecipeDetails();
    _recipe = widget.recipe;
    _isLoading = false;
  }

  // Future<void> _loadRecipeDetails() async {
  //   try {
  //     final recipe = await _apiService.fetchRecipeDetail(widget.recipe.id);
  //     if (!mounted) return;
  //     setState(() {
  //       _recipe = recipe;
  //       _isLoading = false;
  //     });
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() {
  //       _isLoading = false;
  //     });
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Failed to load recipe: $e')));
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_recipe.name),
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, favoritesProvider, child) {
              final bool isFavorite = favoritesProvider.isFavorite(_recipe);
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
                onPressed: () {
                  favoritesProvider.toggleFavorite(context, _recipe);
                },
              );
            },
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image with Frame/Padding and rounded corners
          ClipRRect(
            borderRadius: BorderRadius.circular(16.0),
            child: Image.network(
              _recipe.imageUrl,
              fit: BoxFit.cover,
              height: 250,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 250,
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // 2. Recipe Name and Time
          Text(
            _recipe.name,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_recipe.totalTime > 0)
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 20, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${_recipe.totalTime} min',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          const SizedBox(height: 24),

          // 3. Toggle Buttons for Ingredients/Instructions
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _selectedTabIndex = 0),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _selectedTabIndex == 0
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    foregroundColor: _selectedTabIndex == 0
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.primary,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  child: const Text('Ingredients'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _selectedTabIndex = 1),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _selectedTabIndex == 1
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    foregroundColor: _selectedTabIndex == 1
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.primary,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  child: const Text('Instructions'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4. Content based on selection
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _selectedTabIndex == 0
                ? _buildIngredientsList()
                : _buildInstructionsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsList() {
    if (_recipe.ingredients.isEmpty) {
      return const Center(child: Text('No ingredients available.'));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recipe.ingredients.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 20,
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _recipe.ingredients[index],
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstructionsList() {
    if (_recipe.steps.isEmpty) {
      return const Center(child: Text('No instructions available.'));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recipe.steps.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${index + 1}.',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _recipe.steps[index],
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
