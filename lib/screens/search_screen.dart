import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;
  const SearchScreen({super.key, required this.favoriteIds, required this.onToggleFavorite});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final api = MealApi();
  final controller = TextEditingController();
  Timer? debounce;
  int searchVersion = 0;
  bool loading = false;
  String? error;
  List<Meal> meals = [];
  bool searched = false;

  @override
  void dispose() {
    debounce?.cancel();
    controller.dispose();
    super.dispose();
  }

  void scheduleSearch(String text) {
    debounce?.cancel();
    ++searchVersion; // Cancel the effect of old in-flight responses.
    if (text.trim().isEmpty) {
      setState(() { meals = []; searched = false; loading = false; error = null; });
      return;
    }
    debounce = Timer(const Duration(milliseconds: 400), () => search(text));
  }

  Future<void> search(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;
    final version = ++searchVersion;
    setState(() { loading = true; searched = true; error = null; });
    try {
      final result = await api.searchMeals(query);
      if (mounted && version == searchVersion) setState(() => meals = result);
    } catch (_) {
      if (mounted && version == searchVersion) setState(() => error = 'Search failed. Check your internet connection.');
    } finally {
      if (mounted && version == searchVersion) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.all(16), child: TextField(
      controller: controller,
      onChanged: scheduleSearch,
      onSubmitted: (text) { debounce?.cancel(); search(text); },
      decoration: InputDecoration(
        hintText: 'Search for a meal, e.g. chicken',
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: 'Clear search',
          onPressed: () { controller.clear(); scheduleSearch(''); },
          icon: const Icon(Icons.clear),
        ),
      ),
    )),
    Expanded(child: loading ? const LoadingView()
      : error != null ? MessageView(message: error!, retry: () => search(controller.text))
      : !searched ? const MessageView(message: 'Type a meal name to search.')
      : meals.isEmpty ? const MessageView(message: 'No meals found. Try another name.')
      : ListView.builder(
        itemCount: meals.length,
        itemBuilder: (_, i) => MealCard(meal: meals[i], favoriteIds: widget.favoriteIds, onToggleFavorite: widget.onToggleFavorite),
      )),
  ]);
}
