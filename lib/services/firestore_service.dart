import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Dapatkan user ID saat ini
  String? get _userId => _auth.currentUser?.uid;

  // Referensi ke koleksi favorit pengguna saat ini
  CollectionReference get _favoritesCollection {
    if (_userId == null) {
      throw Exception("User is not logged in.");
    }
    return _db.collection('users').doc(_userId).collection('favorites');
  }

  /// ❤️ Tambah resep ke favorit
  Future<void> addFavorite(RecipeModel recipe) async {
    await _favoritesCollection.doc(recipe.id.toString()).set(recipe.toJson());
  }

  /// 💔 Hapus resep dari favorit
  Future<void> removeFavorite(int recipeId) async {
    await _favoritesCollection.doc(recipeId.toString()).delete();
  }

  /// 🤔 Cek apakah resep sudah favorit
  Future<bool> isFavorite(int recipeId) async {
    final doc = await _favoritesCollection.doc(recipeId.toString()).get();
    return doc.exists;
  }

  /// 📚 Ambil semua resep favorit
  Stream<List<RecipeModel>> getFavoriteRecipes() {
    return _favoritesCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => RecipeModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
