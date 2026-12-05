import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import '../widgets/meal_card.dart';

class FavoritesScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final bool favoritesLoaded;
  final String? favoriteError;
  final VoidCallback onRetryFavorites;
  final Future<bool> Function(String) onToggleFavorite;
  const FavoritesScreen({
    super.key,
    required this.favoriteIds,
    required this.favoritesLoaded,
    required this.favoriteError,
    required this.onRetryFavorites,
    required this.onToggleFavorite,
  });
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final api = MealApi();
  List<Meal> meals = [];
  bool loading = false;
  String? error;
  int version = 0;

  @override
  void initState() {
    super.initState();
    if (widget.favoritesLoaded) load();
  }

  @override
  void didUpdateWidget(covariant FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.favoritesLoaded != widget.favoritesLoaded ||
        !_sameIds(oldWidget.favoriteIds, widget.favoriteIds)) {
      load();
    }
  }

  bool _sameIds(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

  Future<void> load() async {
    final current = ++version;
    final ids = widget.favoriteIds.toList();
    if (ids.isEmpty) {
      setState(() { meals = []; loading = false; error = null; });
      return;
    }
    setState(() { loading = true; error = null; });
    try {
      // Load each favorite's full recipe only when the favorites screen needs it.
      final results = await Future.wait(ids.map(api.fetchMealById));
      if (mounted && version == current) setState(() => meals = results);
    } catch (_) {
      if (mounted && version == current) setState(() => error = 'Could not load favorites. Check your connection.');
    } finally {
      if (mounted && version == current) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.favoritesLoaded) return const LoadingView();
    if (widget.favoriteError != null) return MessageView(message: widget.favoriteError!, retry: widget.onRetryFavorites);
    if (loading) return const LoadingView();
    if (error != null) return MessageView(message: error!, retry: load);
    if (widget.favoriteIds.isEmpty) return const MessageView(message: 'No favorites yet. Tap the heart on a recipe to save it.');
    if (meals.isEmpty) return MessageView(message: 'No recipes to show.', retry: load);
    return RefreshIndicator(onRefresh: load, child: ListView.builder(
      itemCount: meals.length,
      itemBuilder: (_, i) => MealCard(meal: meals[i], favoriteIds: widget.favoriteIds, onToggleFavorite: widget.onToggleFavorite),
    ));
  }
}
