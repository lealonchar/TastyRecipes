import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../models/recipe.dart';

class MealApiService {
  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  final http.Client _client;

  Future<List<MealCategory>> getCategories() async {
    final data = await _get('/categories.php');
    return ((data['categories'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(MealCategory.fromJson)
        .toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('/filter.php', {'c': category});
    return ((data['meals'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(Meal.fromJson)
        .toList();
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('/search.php', {'s': query});
    return ((data['meals'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(Meal.fromJson)
        .toList();
  }

  Future<Recipe> getRecipe(String id) async {
    final data = await _get('/lookup.php', {'i': id});
    final meals = (data['meals'] as List?) ?? [];
    if (meals.isEmpty || meals.first is! Map<String, dynamic>) {
      throw const MealApiException('Recipe not found.');
    }
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Recipe> getRandomRecipe() async {
    final data = await _get('/random.php');
    final meals = (data['meals'] as List?) ?? [];
    if (meals.isEmpty || meals.first is! Map<String, dynamic>) {
      throw const MealApiException('Could not load a random recipe.');
    }
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.parse('$_baseUrl$endpoint').replace(queryParameters: query);
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw MealApiException(
          'The server returned an error (${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const MealApiException(
            'The server returned an invalid response.');
      }
      return decoded;
    } on MealApiException {
      rethrow;
    } catch (_) {
      throw const MealApiException(
        'Could not connect to TheMealDB. Check your internet connection.',
      );
    }
  }
}

class MealApiException implements Exception {
  const MealApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
