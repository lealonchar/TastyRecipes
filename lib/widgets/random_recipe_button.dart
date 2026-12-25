import 'package:flutter/material.dart';

import '../screens/recipe_screen.dart';
import '../services/meal_api_service.dart';

class RandomRecipeButton extends StatefulWidget {
  const RandomRecipeButton({super.key, required this.api});
  final MealApiService api;

  @override
  State<RandomRecipeButton> createState() => _RandomRecipeButtonState();
}

class _RandomRecipeButtonState extends State<RandomRecipeButton> {
  bool _loading = false;

  Future<void> _openRandom() async {
    setState(() => _loading = true);
    try {
      final recipe = await widget.api.getRandomRecipe();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RecipeScreen(
            api: widget.api,
            mealId: recipe.id,
            initialRecipe: recipe,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is MealApiException
          ? error.message
          : 'Could not load a random recipe.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Random recipe',
        onPressed: _loading ? null : _openRandom,
        icon: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.casino_outlined),
      );
}
