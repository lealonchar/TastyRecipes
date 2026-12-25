import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/screen_state.dart';
import '../widgets/search_box.dart';
import 'recipe_screen.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key, required this.api, required this.category});
  final MealApiService api;
  final String category;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> _categoryMeals;
  late Future<List<Meal>> _meals;
  String _query = '';
  Timer? _debounce;
  int _searchVersion = 0;

  @override
  void initState() {
    super.initState();
    _categoryMeals = widget.api.getMealsByCategory(widget.category);
    _meals = _categoryMeals;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final version = ++_searchVersion;
    final normalized = query.trim();
    if (normalized.isEmpty) {
      setState(() => _meals = _categoryMeals);
      return;
    }
    try {
      final results = await Future.wait([
        widget.api.searchMeals(normalized),
        _categoryMeals,
      ]);
      if (!mounted || version != _searchVersion) return;
      final result = results[0];
      final allowedIds = results[1].map((meal) => meal.id).toSet();
      setState(
        () => _meals = Future.value(
          result.where((meal) => allowedIds.contains(meal.id)).toList(),
        ),
      );
    } catch (error) {
      if (!mounted || version != _searchVersion) return;
      setState(() => _meals = Future.error(error));
    }
  }

  void _onSearch(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
    if (value.trim().isEmpty) {
      _search('');
    }
  }

  void _retry() {
    if (_query.trim().isEmpty) {
      setState(() => _meals = _categoryMeals);
    } else {
      _search(_query);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            widget.category,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [RandomRecipeButton(api: widget.api)],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SearchBox(hint: 'Search meals', onChanged: _onSearch),
            ),
            Expanded(
              child: FutureBuilder<List<Meal>>(
                future: _meals,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final message = snapshot.error is MealApiException
                        ? (snapshot.error as MealApiException).message
                        : 'Could not load meals.';
                    return ScreenState(message: message, onRetry: _retry);
                  }
                  final meals = snapshot.data ?? [];
                  if (meals.isEmpty) {
                    return const ScreenState(message: 'No meals found.');
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                    itemCount: meals.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      mainAxisExtent: 250,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) => MealCard(
                      meal: meals[index],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RecipeScreen(
                            api: widget.api,
                            mealId: meals[index].id,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
}
