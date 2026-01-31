import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  CollectionReference get _favoritesCollection {
    if (_userId == null) {
      throw Exception("User is not logged in.");
    }
    return _db.collection('users').doc(_userId).collection('favorites');
  }

  Future<void> addFavorite(RecipeModel recipe) async {
    if (_userId == null) return;
    try {
      await _favoritesCollection.doc(recipe.id.toString()).set(recipe.toJson());
    } catch (e, s) {
      developer.log(
        'Error adding favorite',
        name: 'FirestoreService.addFavorite',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> removeFavorite(int recipeId) async {
    if (_userId == null) return;
    try {
      await _favoritesCollection.doc(recipeId.toString()).delete();
    } catch (e, s) {
      developer.log(
        'Error removing favorite',
        name: 'FirestoreService.removeFavorite',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<bool> isFavorite(int recipeId) async {
    if (_userId == null) {
      return false;
    }
    try {
      final doc = await _favoritesCollection.doc(recipeId.toString()).get();
      return doc.exists;
    } catch (e, s) {
      developer.log(
        'Error checking favorite status',
        name: 'FirestoreService.isFavorite',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  Stream<List<RecipeModel>> getFavoriteRecipes() {
    if (_userId == null) {
      return Stream.value([]);
    }
    try {
      return _favoritesCollection
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) {
                  try {
                    return RecipeModel.fromJson(
                      doc.data() as Map<String, dynamic>,
                    );
                  } catch (e, s) {
                    developer.log(
                      'Error parsing recipe from Firestore',
                      name: 'FirestoreService.getFavoriteRecipes',
                      error: e,
                      stackTrace: s,
                    );
                    return null;
                  }
                })
                .where((recipe) => recipe != null)
                .cast<RecipeModel>()
                .toList();
          })
          .handleError((error, stackTrace) {
            developer.log(
              'Error fetching favorites stream',
              name: 'FirestoreService.getFavoriteRecipes',
              error: error,
              stackTrace: stackTrace,
            );
          });
    } catch (e, s) {
      developer.log(
        'Error creating favorites stream',
        name: 'FirestoreService.getFavoriteRecipes.initial',
        error: e,
        stackTrace: s,
      );
      return Stream.value([]);
    }
  }
}
