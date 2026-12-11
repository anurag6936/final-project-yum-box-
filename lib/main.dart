import 'package:flutter/material.dart';

import 'app_info.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'services/settings_storage.dart';

void main() {
  runApp(const YumboxApp());
}

/// The root of the app. It is a StatefulWidget because it remembers
/// whether dark mode is on (bonus feature).
class YumboxApp extends StatefulWidget {
  const YumboxApp({super.key});

  @override
  State<YumboxApp> createState() => _YumboxAppState();
}

class _YumboxAppState extends State<YumboxApp> {
  final SettingsStorage _settings = SettingsStorage();
  bool _isDarkMode = false;

  // My color theme: a warm tomato orange.
  static const Color _seedColor = Color(0xFFE4572E);

  @override
  void initState() {
    super.initState();
    _loadDarkMode();
  }

  Future<void> _loadDarkMode() async {
    final isDark = await _settings.loadDarkMode();
    setState(() => _isDarkMode = isDark);
  }

  void _setDarkMode(bool isDark) {
    setState(() => _isDarkMode = isDark);
    _settings.saveDarkMode(isDark);
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: brightness,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainScreen(
        isDarkMode: _isDarkMode,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}

/// The screen with the bottom navigation bar (Home, Search, Favorites).
class MainScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  const MainScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; // which tab is selected

  @override
  Widget build(BuildContext context) {
    // Only the selected tab is built. This means the Favorites screen
    // loads the saved favorites again every time its tab is opened.
    final Widget body;
    if (_currentIndex == 0) {
      body = HomeScreen(
        isDarkMode: widget.isDarkMode,
        onDarkModeChanged: widget.onDarkModeChanged,
        onOpenSearch: () => setState(() => _currentIndex = 1),
      );
    } else if (_currentIndex == 1) {
      body = const SearchScreen();
    } else {
      body = const FavoritesScreen();
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) =>
            setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
