import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import '../widgets/meal_card.dart';

class MealListScreen extends StatefulWidget {
  final String category;
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;
  const MealListScreen({super.key, required this.category, required this.favoriteIds, required this.onToggleFavorite});
  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final api = MealApi();
  bool loading = true;
  String? error;
  List<Meal> meals = [];

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await api.fetchMealsByCategory(widget.category);
      if (mounted) setState(() => meals = result);
    } catch (_) {
      if (mounted) setState(() => error = 'Could not load meals. Check your connection.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.category)),
    body: loading ? const LoadingView() : error != null
      ? MessageView(message: error!, retry: load)
      : meals.isEmpty ? const MessageView(message: 'No meals in this category.')
      : RefreshIndicator(onRefresh: load, child: ListView.builder(
        itemCount: meals.length,
        itemBuilder: (_, i) => MealCard(meal: meals[i], favoriteIds: widget.favoriteIds, onToggleFavorite: widget.onToggleFavorite),
      )),
  );
}
