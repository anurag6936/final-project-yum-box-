import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

/// Search tab: the user types a meal name and sees the matching meals.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();

  List<Meal> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false; // false before the first search
  String? _error;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose(); // free the controller when the screen is closed
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus(); // hide the keyboard
    setState(() {
      _isLoading = true;
      _error = null;
      _hasSearched = true;
      _lastQuery = query;
    });

    try {
      final results = await _api.searchMeals(query);
      if (!mounted) return;
      setState(() {
        _results = results;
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
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Type a meal name, e.g. chicken',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  tooltip: 'Search',
                  onPressed: _search,
                ),
              ),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _search);
    }
    if (!_hasSearched) {
      return const Center(child: Text('Search for a recipe by its name.'));
    }
    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 64),
              const SizedBox(height: 12),
              Text(
                'No meals found for "$_lastQuery".\nTry another name.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final meal = _results[index];
        return MealCard(
          meal: meal,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MealDetailScreen(mealId: meal.id),
            ),
          ),
        );
      },
    );
  }
}
