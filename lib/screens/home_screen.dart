import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/category.dart';
import '../services/meal_api.dart';
import '../widgets/category_card.dart';
import '../widgets/error_view.dart';
import 'about_screen.dart';
import 'area_list_screen.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

/// Home tab (the dashboard): a greeting, a search shortcut,
/// quick actions, and all meal categories in a grid.
class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  /// Called when the user taps the search bar, so the parent
  /// can switch to the Search tab.
  final VoidCallback onOpenSearch;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onOpenSearch,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _error; // null means "no error"

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  /// Loads the categories from the API.
  /// [showLoading] is false for pull-to-refresh, because the
  /// RefreshIndicator already shows its own spinner.
  Future<void> _loadCategories({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return; // the screen was closed while waiting
      setState(() {
        _categories = categories;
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

  void _openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealListScreen(
          title: category.name,
          category: category.name,
        ),
      ),
    );
  }

  /// Bonus: open a random recipe. A null mealId means "random".
  void _openRandomMeal() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MealDetailScreen()),
    );
  }

  void _openAreas() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AreaListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(appName),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            icon: Icon(widget.isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => widget.onDarkModeChanged(!widget.isDarkMode),
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutScreen()),
            ),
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
      return ErrorView(message: _error!, onRetry: _loadCategories);
    }

    return RefreshIndicator(
      onRefresh: () => _loadCategories(showLoading: false),
      child: CustomScrollView(
        // Always scrollable so pull-to-refresh works even with few items.
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _Greeting(),
                const SizedBox(height: 16),
                _SearchShortcut(onTap: widget.onOpenSearch),
                const SizedBox(height: 24),
                const _SectionHeader(title: 'Quick actions'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.shuffle,
                        title: 'Surprise me',
                        subtitle: 'Random recipe',
                        isPrimary: true,
                        onTap: _openRandomMeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.public,
                        title: 'By country',
                        subtitle: 'World cuisines',
                        isPrimary: false,
                        onTap: _openAreas,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Categories',
                  trailing: '${_categories.length} total',
                ),
                const SizedBox(height: 12),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid(
              // Cards are at most 180 px wide, so phones get 2 columns
              // and tablets / landscape get more.
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final category = _categories[index];
                  return CategoryCard(
                    category: category,
                    onTap: () => _openCategory(category),
                  );
                },
                childCount: _categories.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "What would you like to cook today?" header at the top of the dashboard.
class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, food lover!',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'What would you like to cook today?',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Looks like a search field, but just opens the Search tab when tapped.
class _SearchShortcut extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchShortcut({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Search recipes',
      child: Material(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.search, color: colors.onSurfaceVariant),
                const SizedBox(width: 12),
                Text(
                  'Search recipes...',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A section title, with optional small text on the right.
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// A big tappable card for a shortcut like "Surprise me".
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isPrimary;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background =
        isPrimary ? colors.primaryContainer : colors.tertiaryContainer;
    final foreground =
        isPrimary ? colors.onPrimaryContainer : colors.onTertiaryContainer;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground, size: 28),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
