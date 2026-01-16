class RecipeModel {
  final int id;
  final String name;
  final String imageUrl;
  final String description;
  final int totalTime;
  final List<String> ingredients;
  final List<String> steps;

  RecipeModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.totalTime,
    required this.ingredients,
    required this.steps,
  });

  /// Factory untuk parsing data dari API Tasty
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Tanpa nama',
      imageUrl: (json['thumbnail_url'] ?? '') as String,
      description: json['description'] ?? '',
      totalTime: (json['total_time_minutes'] is int)
          ? json['total_time_minutes']
          : 0,
      ingredients: _parseIngredients(json),
      steps: _parseSteps(json),
    );
  }

  static List<String> _parseIngredients(Map<String, dynamic> json) {
    if (json['sections'] == null) return [];

    final List<String> ingredients = [];
    for (final section in json['sections']) {
      final components = section['components'] as List?;
      if (components != null) {
        for (final c in components) {
          final raw = c['raw_text'];
          if (raw is String && raw.isNotEmpty) {
            ingredients.add(raw);
          }
        }
      }
    }
    return ingredients;
  }

  static List<String> _parseSteps(Map<String, dynamic> json) {
    if (json['instructions'] == null) return [];

    final List<String> steps = [];
    for (final step in json['instructions']) {
      final text = step['display_text'];
      if (text is String && text.isNotEmpty) {
        steps.add(text);
      }
    }
    return steps;
  }
}
