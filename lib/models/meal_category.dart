class MealCategory {
  const MealCategory({
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  final String name;
  final String thumbnail;
  final String description;

  factory MealCategory.fromJson(Map<String, dynamic> json) => MealCategory(
        name: json['strCategory']?.toString() ?? 'Unknown category',
        thumbnail: json['strCategoryThumb']?.toString() ?? '',
        description: json['strCategoryDescription']?.toString() ?? '',
      );
}
