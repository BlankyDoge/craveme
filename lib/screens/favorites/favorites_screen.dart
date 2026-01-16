import 'package:flutter/material.dart';

import '../../models/recipe_model.dart';
import '../recipe/recipe_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔴 Dummy favorites (nanti ganti Firestore / Provider)
    final List<RecipeModel> favoriteRecipes = [];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ❤️ TITLE
          Text(
            'Resep Favorit',
            style: Theme.of(context).textTheme.headlineLarge,
          ),

          const SizedBox(height: 16),

          /// 📋 CONTENT
          Expanded(
            child: favoriteRecipes.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada resep favorit',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    itemCount: favoriteRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = favoriteRecipes[index];

                      return Card(
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              recipe.imageUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                            ),
                          ),
                          title: Text(recipe.name),
                          subtitle: Text('${recipe.totalTime} menit'),
                          trailing: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailScreen(recipeId: recipe.id),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
