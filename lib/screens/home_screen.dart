import 'package:material_ui/material_ui.dart';
import '../models/category.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import 'meal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;
  const HomeScreen({super.key, required this.favoriteIds, required this.onToggleFavorite});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final api = MealApi();
  List<Category> categories = [];
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await api.fetchCategories();
      if (mounted) setState(() => categories = result);
    } catch (_) {
      if (mounted) setState(() => error = 'Could not load categories. Check your internet connection.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingView();
    if (error != null) return MessageView(message: error!, retry: load);
    if (categories.isEmpty) return MessageView(message: 'No categories are available.', retry: load);
    return RefreshIndicator(
      onRefresh: load,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 1.05, crossAxisSpacing: 10, mainAxisSpacing: 10,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => MealListScreen(category: category.name, favoriteIds: widget.favoriteIds, onToggleFavorite: widget.onToggleFavorite),
              )),
              child: Column(children: [
                Expanded(child: RecipeImage(url: category.imageUrl, width: double.infinity)),
                Padding(padding: const EdgeInsets.all(10), child: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold))),
              ]),
            ),
          );
        },
      ),
    );
  }
}
