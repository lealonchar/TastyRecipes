import 'meal.dart';

class Ingredient {
  const Ingredient(this.name, this.measure);

  final String name;
  final String measure;
}

class Recipe extends Meal {
  const Recipe({
    required super.id,
    required super.name,
    required super.thumbnail,
    required this.instructions,
    required this.category,
    required this.area,
    required this.youtubeUrl,
    required this.ingredients,
  });

  final String instructions;
  final String category;
  final String area;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = json['strIngredient$i']?.toString().trim() ?? '';
      final measure = json['strMeasure$i']?.toString().trim() ?? '';
      if (name.isNotEmpty) ingredients.add(Ingredient(name, measure));
    }
    return Recipe(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Unknown meal',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      youtubeUrl: json['strYoutube']?.toString() ?? '',
      ingredients: ingredients,
    );
  }
}
