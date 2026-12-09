
import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import 'meal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;

  const HomeScreen({
    super.key,
    required this.favoriteIds,
    required this.onToggleFavorite,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final api = MealApi();

  List<Category> categories = [];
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
      final result = await api.fetchCategories();

      if (mounted) {
        setState(() {
          categories = result;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Could not load categories. Check your internet connection.';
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
    if (loading) {
      return const LoadingView();
    }

    if (error != null) {
      return MessageView(message: error!, retry: load);
    }

    if (categories.isEmpty) {
      return MessageView(
        message: 'No categories are available.',
        retry: load,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        // Change the columns based on screen size.
        int columns = 2;

        if (screenWidth >= 1100) {
          columns = 5;
        } else if (screenWidth >= 800) {
          columns = 4;
        } else if (screenWidth >= 550) {
          columns = 3;
        }

        return RefreshIndicator(
          onRefresh: load,
          child: CustomScrollView(
            slivers: [
              // Welcome heading
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'What would you like to cook?',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Explore delicious recipes from around the world.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Explore Categories',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Responsive category grid
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverGrid(
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    mainAxisExtent: 215,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final category = categories[index];

                      return Card(
                        elevation: 2,
                        margin: EdgeInsets.zero,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MealListScreen(
                                  category: category.name,
                                  favoriteIds: widget.favoriteIds,
                                  onToggleFavorite:
                                      widget.onToggleFavorite,
                                ),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              // Food image
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  color: const Color(0xFFFFF5EF),
                                  child: Image.network(
                                    category.imageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return const Icon(
                                        Icons.restaurant,
                                        size: 48,
                                        color: Colors.grey,
                                      );
                                    },
                                  ),
                                ),
                              ),

                              // Category name
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 14,
                                ),
                                child: Text(
                                  category.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF42312C),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: categories.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
