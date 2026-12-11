import 'package:flutter/material.dart';

import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import 'meal_list_screen.dart';

/// Bonus: list of areas (countries). Tapping one shows its meals.
class AreaListScreen extends StatefulWidget {
  const AreaListScreen({super.key});

  @override
  State<AreaListScreen> createState() => _AreaListScreenState();
}

class _AreaListScreenState extends State<AreaListScreen> {
  final MealApi _api = MealApi();

  List<String> _areas = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final areas = await _api.fetchAreas();
      if (!mounted) return;
      setState(() {
        _areas = areas;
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
      appBar: AppBar(title: const Text('Browse by country')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadAreas);
    }

    return ListView.separated(
      itemCount: _areas.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final area = _areas[index];
        return ListTile(
          leading: const Icon(Icons.flag_outlined),
          title: Text(area),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MealListScreen(title: '$area meals', area: area),
            ),
          ),
        );
      },
    );
  }
}
