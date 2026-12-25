import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/recipe.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_image.dart';
import '../widgets/screen_state.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({
    super.key,
    required this.api,
    required this.mealId,
    this.initialRecipe,
  });
  final MealApiService api;
  final String mealId;
  final Recipe? initialRecipe;

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  late Future<Recipe> _recipe;

  @override
  void initState() {
    super.initState();
    _recipe = widget.initialRecipe != null
        ? Future<Recipe>.value(widget.initialRecipe!)
        : widget.api.getRecipe(widget.mealId);
  }

  void _retry() =>
      setState(() => _recipe = widget.api.getRecipe(widget.mealId));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Recipe')),
        body: FutureBuilder<Recipe>(
          future: _recipe,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              final message = snapshot.error is MealApiException
                  ? (snapshot.error as MealApiException).message
                  : 'Could not load the recipe.';
              return ScreenState(message: message, onRetry: _retry);
            }
            return _RecipeContent(recipe: snapshot.data!);
          },
        ),
      );
}

class _RecipeContent extends StatelessWidget {
  const _RecipeContent({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1.2,
                  child:
                      MealImage(url: recipe.thumbnail, width: double.infinity),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (recipe.category.isNotEmpty ||
                          recipe.area.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          [
                            recipe.category,
                            recipe.area,
                          ].where((e) => e.isNotEmpty).join(' · '),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                      const SizedBox(height: 26),
                      Text(
                        'Ingredients',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...recipe.ingredients.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(item.name)),
                              if (item.measure.isNotEmpty)
                                Text(
                                  item.measure,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: Colors.black54),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Instructions',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        recipe.instructions.isEmpty
                            ? 'No instructions are available for this recipe.'
                            : recipe.instructions,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(height: 1.6),
                      ),
                      if (recipe.youtubeUrl.startsWith('https://')) ...[
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: () => launchUrl(
                            Uri.parse(recipe.youtubeUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.play_circle_outline),
                          label: const Text('Watch on YouTube'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}
