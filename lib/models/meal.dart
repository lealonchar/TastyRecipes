class Meal {
  const Meal({required this.id, required this.name, required this.thumbnail});

  final String id;
  final String name;
  final String thumbnail;

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        id: json['idMeal']?.toString() ?? '',
        name: json['strMeal']?.toString() ?? 'Unknown meal',
        thumbnail: json['strMealThumb']?.toString() ?? '',
      );
}
