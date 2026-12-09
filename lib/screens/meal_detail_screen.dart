
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;

  const MealDetailScreen({
    super.key,
    required this.mealId,
    required this.favoriteIds,
    required this.onToggleFavorite,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi api = MealApi();

  Meal? meal;
  bool loading = true;
  String? error;
  bool saving = false;
  bool localFavorite = false;

  @override
  void initState() {
    super.initState();
    localFavorite = widget.favoriteIds.contains(widget.mealId);
    load();
  }

  @override
  void didUpdateWidget(covariant MealDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.favoriteIds != widget.favoriteIds ||
        oldWidget.mealId != widget.mealId) {
      localFavorite = widget.favoriteIds.contains(widget.mealId);
    }
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await api.fetchMealById(widget.mealId);

      if (!mounted) return;

      setState(() {
        meal = result;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        error = 'Could not load this recipe. Please retry.';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> toggle() async {
    if (saving) return;

    setState(() {
      saving = true;
    });

    try {
      final success = await widget.onToggleFavorite(widget.mealId);

      if (!mounted) return;

      setState(() {
        saving = false;

        if (success) {
          localFavorite = !localFavorite;
        }
      });

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save favorite. Please retry.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong while saving.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF6),

      appBar: AppBar(
        title: const Text(
          'Recipe Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            onPressed:
                loading || meal == null || saving ? null : toggle,

            icon: Icon(
              localFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),

            color: localFavorite ? Colors.red : null,

            tooltip: localFavorite
                ? 'Remove from favorites'
                : 'Add to favorites',
          ),
        ],
      ),

      body: loading
          ? const LoadingView()
          : error != null
              ? MessageView(
                  message: error!,
                  retry: load,
                )
              : meal == null
                  ? const MessageView(
                      message: 'Recipe not found.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),

                      children: [
                        // Recipe image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),

                          child: RecipeImage(
                            url: meal!.imageUrl,
                            width: double.infinity,
                            height: 230,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Recipe name
                        Text(
                          meal!.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall,
                        ),

                        const SizedBox(height: 8),

                        // Category
                        Text(
                          'Category: ${meal!.category.isEmpty ? 'Unknown' : meal!.category}',
                        ),

                        // Country
                        Text(
                          'Area: ${meal!.area.isEmpty ? 'Unknown' : meal!.area}',
                        ),

                        const SizedBox(height: 18),

                        // Ingredients
                        Text(
                          'Ingredients',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge,
                        ),

                        const SizedBox(height: 8),

                        ...meal!.ingredients.map(
                          (ingredient) => Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 3),

                            child: Text('• $ingredient'),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Cooking instructions
                        Text(
                          'Instructions',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge,
                        ),

                        const SizedBox(height: 8),

                        SelectableText(
                          meal!.instructions.isEmpty
                              ? 'No instructions provided.'
                              : meal!.instructions,
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
    );
  }
}
