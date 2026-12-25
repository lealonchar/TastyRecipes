import 'package:flutter/material.dart';

import '../models/meal_category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/screen_state.dart';
import '../widgets/search_box.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.api});
  final MealApiService api;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<MealCategory>> _categories;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categories = widget.api.getCategories();
  }

  void _retry() => setState(() => _categories = widget.api.getCategories());

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Tasty Recipes',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [RandomRecipeButton(api: widget.api)],
        ),
        body: FutureBuilder<List<MealCategory>>(
          future: _categories,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is MealApiException
                  ? (snapshot.error as MealApiException).message
                  : 'Could not load categories.';
              return ScreenState(message: message, onRetry: _retry);
            }
            final all = snapshot.data ?? [];
            final categories = all
                .where(
                  (item) =>
                      item.name.toLowerCase().contains(_query.toLowerCase()),
                )
                .toList();
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: SearchBox(
                      hint: 'Search categories',
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                ),
                if (categories.isEmpty)
                  const SliverFillRemaining(
                    child: ScreenState(message: 'No categories found.'),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                    sliver: SliverGrid.builder(
                      itemCount: categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 360,
                        mainAxisExtent: 360,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return CategoryCard(
                          category: category,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MealsScreen(
                                api: widget.api,
                                category: category.name,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
