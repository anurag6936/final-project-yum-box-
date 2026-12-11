import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';

/// Shows the full recipe of one meal.
/// If [mealId] is null, a random meal is loaded (bonus feature).
class MealDetailScreen extends StatefulWidget {
  final String? mealId;

  const MealDetailScreen({super.key, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _favorites = FavoritesStorage();

  Meal? _meal; // null until the recipe is loaded
  bool _isFavorite = false;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final Meal meal;
      if (widget.mealId == null) {
        meal = await _api.fetchRandomMeal();
      } else {
        meal = await _api.fetchMealDetail(widget.mealId!);
      }
      final isFavorite = await _favorites.isFavorite(meal.id);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _isFavorite = isFavorite;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;

    final isNowFavorite = await _favorites.toggleFavorite(meal);
    if (!mounted) return;
    setState(() => _isFavorite = isNowFavorite);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isNowFavorite
            ? 'Added to favorites'
            : 'Removed from favorites'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// Bonus: open the recipe video in YouTube (or the browser).
  Future<void> _openVideo(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_meal?.name ?? 'Recipe'),
        actions: [
          if (_meal != null)
            IconButton(
              tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : null,
              ),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadMeal);
    }

    final meal = _meal!;
    final textTheme = Theme.of(context).textTheme;
    final hasVideo = meal.youtubeUrl != null && meal.youtubeUrl!.isNotEmpty;

    return ListView(
      children: [
        Image.network(
          meal.thumbnail,
          height: 260,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox(
            height: 260,
            child: Icon(Icons.restaurant, size: 80),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.category, size: 18),
                    label: Text(meal.category ?? 'Unknown'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.public, size: 18),
                    label: Text(meal.area ?? 'Unknown'),
                  ),
                ],
              ),
              if (hasVideo) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _openVideo(meal.youtubeUrl!),
                  icon: const Icon(Icons.play_circle),
                  label: const Text('Watch on YouTube'),
                ),
              ],
              const SizedBox(height: 16),
              Text('Ingredients', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              // One row for each ingredient, e.g. "• 3/4 cup soy sauce".
              for (final ingredient in meal.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('•  $ingredient', style: textTheme.bodyLarge),
                ),
              const SizedBox(height: 16),
              Text('Instructions', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                meal.instructions ?? 'No instructions.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}
