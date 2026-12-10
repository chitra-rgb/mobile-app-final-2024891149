
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import '../widgets/meal_card.dart';

class MealListScreen extends StatefulWidget {
  final String category;
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;

  const MealListScreen({
    super.key,
    required this.category,
    required this.favoriteIds,
    required this.onToggleFavorite,
  });

  @override
  State<MealListScreen> createState() =>
      _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi api = MealApi();

  List<Meal> meals = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result =
          await api.fetchMealsByCategory(widget.category);

      if (mounted) {
        setState(() {
          meals = result;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error =
              'Could not load meals. Check your internet connection.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color.fromARGB(255, 202, 157, 121),

      appBar: AppBar(
        title: Text(
          widget.category,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFFFFAF7),
      ),

      body: loading
          ? const LoadingView()
          : error != null
              ? MessageView(
                  message: error!,
                  retry: load,
                )
              : meals.isEmpty
                  ? const Center(
                      child: Text('No meals available.'),
                    )
                  : RefreshIndicator(
                      onRefresh: load,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 1050,
                          ),
                          child: ListView.builder(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(12),
                            itemCount: meals.length,
                            itemBuilder: (context, index) {
                              return MealCard(
                                meal: meals[index],
                                favoriteIds: widget.favoriteIds,
                                onToggleFavorite:
                                    widget.onToggleFavorite,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
    );
  }
}
