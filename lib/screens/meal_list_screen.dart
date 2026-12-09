
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import 'meal_detail_screen.dart';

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
  State<MealListScreen> createState() => _MealListScreenState();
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
      final result = await api.fetchMealsByCategory(
        widget.category,
      );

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

  void openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          mealId: meal.id,
          favoriteIds: widget.favoriteIds,
          onToggleFavorite: widget.onToggleFavorite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF7),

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
                          child: GridView.builder(
                            padding: const EdgeInsets.all(12),

                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 185,
                            ),

                            itemCount: meals.length,

                            itemBuilder: (context, index) {
                              final meal = meals[index];

                              return Card(
                                elevation: 2,
                                margin: EdgeInsets.zero,
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),
                                clipBehavior: Clip.antiAlias,

                                child: InkWell(
                                  onTap: () => openMeal(meal),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Smaller food picture
                                      SizedBox(
                                        height: 108,
                                        child: RecipeImage(
                                          url: meal.imageUrl,
                                          width: double.infinity,
                                          height: 108,
                                        ),
                                      ),

                                      // Recipe name
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceBetween,
                                            children: [
                                              Text(
                                                meal.name,
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  color:
                                                      Color(0xFF382B27),
                                                ),
                                              ),

                                              const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    'View Recipe',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Color(0xFFB65B3A),
                                                    ),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Icon(
                                                    Icons.arrow_forward,
                                                    size: 15,
                                                    color:
                                                        Color(0xFFB65B3A),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
    );
  }
}
