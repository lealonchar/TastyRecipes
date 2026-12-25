import 'package:flutter/material.dart';

class MealImage extends StatelessWidget {
  const MealImage({super.key, required this.url, this.height, this.width});

  final String url;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) => Image.network(
        url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: height,
          width: width,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const Icon(Icons.restaurant, size: 42),
        ),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
                height: height,
                width: width,
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              ),
      );
}
