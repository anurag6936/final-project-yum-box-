import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

/// Shows the meals of one category, or (bonus) of one area.
/// Give either [category] or [area].
class MealListScreen extends StatefulWidget {
  final String title;
  final String? category;
  final String? area;

  const MealListScreen({
    super.key,
    required this.title,
    this.category,
    this.area,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _api = MealApi();

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final List<Meal> meals;
      if (widget.category != null) {
        meals = await _api.fetchMealsByCategory(widget.category!);
      } else {
        meals = await _api.fetchMealsByArea(widget.area ?? '');
      }
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _error = null;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadMeals);
    }
    if (_meals.isEmpty) {
      return const Center(child: Text('No meals in this list.'));
    }

    return RefreshIndicator(
      onRefresh: () => _loadMeals(showLoading: false),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _meals.length,
        itemBuilder: (context, index) {
          final meal = _meals[index];
          return MealCard(
            meal: meal,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                // filter.php only gives id, name and image, so the detail
                // screen loads the full recipe with the meal id.
                builder: (context) => MealDetailScreen(mealId: meal.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
