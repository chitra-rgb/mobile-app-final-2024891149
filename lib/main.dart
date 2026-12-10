import 'package:material_ui/material_ui.dart';

import 'services/meal_api.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/favorites_screen.dart';
import 'services/favorites_storage.dart';

void main() => runApp(const RecipeExplorerApp());

class RecipeExplorerApp extends StatefulWidget {
  const RecipeExplorerApp({super.key});

  @override
  State<RecipeExplorerApp> createState() => _RecipeExplorerAppState();
}

class _RecipeExplorerAppState extends State<RecipeExplorerApp> {
  final FavoritesStorage storage = FavoritesStorage();
  Set<String> favoriteIds = {};
  bool favoritesLoaded = false;
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  String? favoriteError;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final ids = await storage.loadIds();

      if (mounted) {
        setState(() {
          favoriteIds = ids;
          favoritesLoaded = true;
          favoriteError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          favoritesLoaded = true;
          favoriteError = 'Could not load saved favorites.';
        });
      }
    }
  }

  Future<bool> toggleFavorite(String mealId) async {
    try {
      final updated = await storage.loadIds();

      if (!updated.add(mealId)) {
        updated.remove(mealId);
      }

      await storage.saveIds(updated);

      if (mounted) {
        setState(() {
          favoriteIds = updated;
          favoriteError = null;
        });
      }

      return true;
    } catch (_) {
      if (mounted) {
        setState(() {
          favoriteError = 'Could not save favorites. Please retry.';
        });
      }

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Chitra's Kitchen",
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB65B3A),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF29252F),
          centerTitle: true,
        ),
      ),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB65B3A)),
        scaffoldBackgroundColor: const Color.fromARGB(255, 202, 157, 121),
        appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(255, 154, 129, 224),
            centerTitle: true),
      ),
      home: RecipeShell(
        isDarkMode: isDarkMode,
        onToggleTheme: toggleTheme,
        favoriteIds: favoriteIds,
        favoritesLoaded: favoritesLoaded,
        favoriteError: favoriteError,
        onRetryFavorites: _loadFavorites,
        onToggleFavorite: toggleFavorite,
      ),
    );
  }
}

class RecipeShell extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Set<String> favoriteIds;
  final bool favoritesLoaded;
  final String? favoriteError;
  final Future<bool> Function(String) onToggleFavorite;
  final VoidCallback onRetryFavorites;

  const RecipeShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.favoriteIds,
    required this.favoritesLoaded,
    required this.favoriteError,
    required this.onToggleFavorite,
    required this.onRetryFavorites,
  });

  @override
  State<RecipeShell> createState() => _RecipeShellState();
}

class _RecipeShellState extends State<RecipeShell> {
  int currentTab = 0;

  final MealApi api = MealApi();
  bool randomLoading = false;

  Future<void> _openRandomMeal() async {
    if (randomLoading) return;

    setState(() {
      randomLoading = true;
    });

    try {
      final meal = await api.fetchRandomMeal();

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(
            mealId: meal.id,
            favoriteIds: widget.favoriteIds,
            onToggleFavorite: widget.onToggleFavorite,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Could not load a random recipe.',
          ),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _openRandomMeal,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          randomLoading = false;
        });
      }
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: "Chitra's Kitchen",
      applicationVersion: '1.0',
      children: [
        const CircleAvatar(
          radius: 80,
          backgroundImage: AssetImage('assets/profile_photo.jpeg'),
        ),
        const SizedBox(height: 12),
        const Text('Student name: [Dangaura Tharu Chitra]'),
        const Text('Student ID: [2024891149]'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
          favoriteIds: widget.favoriteIds,
          onToggleFavorite: widget.onToggleFavorite),
      SearchScreen(
          favoriteIds: widget.favoriteIds,
          onToggleFavorite: widget.onToggleFavorite),
      FavoritesScreen(
        favoriteIds: widget.favoriteIds,
        favoritesLoaded: widget.favoritesLoaded,
        favoriteError: widget.favoriteError,
        onRetryFavorites: widget.onRetryFavorites,
        onToggleFavorite: widget.onToggleFavorite,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chitra's Kitchen",
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: widget.isDarkMode
                ? 'Switch to Light Mode'
                : 'Switch to Dark Mode',
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
          IconButton(
            onPressed: randomLoading ? null : _openRandomMeal,
            tooltip: 'Random Meal',
            icon: randomLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.shuffle),
          ),
          IconButton(
            onPressed: _showAbout,
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
          ),
        ],
      ),
      body: IndexedStack(index: currentTab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: (index) => setState(() => currentTab = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorites'),
        ],
      ),
    );
  }
}
