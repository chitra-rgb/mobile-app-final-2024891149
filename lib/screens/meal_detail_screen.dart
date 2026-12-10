import 'package:material_ui/material_ui.dart';

import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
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
  final FavoritesStorage storage = FavoritesStorage();

  Meal? meal;
  bool loading = true;
  String? error;
  bool saving = false;
  bool localFavorite = false;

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
      final result = await api.fetchMealById(widget.mealId);
      final savedIds = await storage.loadIds();

      if (!mounted) return;

      setState(() {
        meal = result;
        localFavorite = savedIds.contains(widget.mealId);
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

  Future<void> openYouTube() async {
    final url = Uri.tryParse(meal?.youtubeUrl ?? '');

    if (url == null ||
        url.scheme != 'https' ||
        !['youtube.com', 'www.youtube.com', 'youtu.be', 'm.youtube.com']
            .contains(url.host.toLowerCase())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No valid YouTube video available.'),
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open YouTube video.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open the recipe video.'),
          ),
        );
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
      backgroundColor: const Color.fromARGB(255, 202, 157, 121),
      appBar: AppBar(
        title: const Text(
          'Recipe Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: loading || meal == null || saving ? null : toggle,
            icon: Icon(
              localFavorite ? Icons.favorite : Icons.favorite_border,
            ),
            color: localFavorite ? Colors.red : null,
            tooltip:
                localFavorite ? 'Remove from favorites' : 'Add to favorites',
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
                          style: Theme.of(context).textTheme.headlineSmall,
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

                        if (meal!.youtubeUrl.isNotEmpty)
                          FilledButton.icon(
                            onPressed: openYouTube,
                            icon: const Icon(Icons.play_circle_outline),
                            label: const Text('Watch on YouTube'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          )
                        else
                          const Text('No cooking video available.'),

                        const SizedBox(height: 18),

                        // Ingredients
                        Text(
                          'Ingredients',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),

                        const SizedBox(height: 8),

                        ...meal!.ingredients.map(
                          (ingredient) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text('• $ingredient'),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Cooking instructions
                        Text(
                          'Instructions',
                          style: Theme.of(context).textTheme.titleLarge,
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
