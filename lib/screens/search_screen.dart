import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/load_state.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;

  const SearchScreen({
    super.key,
    required this.favoriteIds,
    required this.onToggleFavorite,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final api = MealApi();
  final controller = TextEditingController();

  Timer? debounce;
  int searchVersion = 0;

  bool loading = false;
  bool searched = false;
  bool areasLoading = true;

  String? error;
  String? areaError;
  String? selectedArea;

  List<Meal> meals = [];
  List<String> areas = [];

  @override
  void initState() {
    super.initState();
    loadAreas();
  }

  Future<void> loadAreas() async {
    setState(() {
      areasLoading = true;
      areaError = null;
    });

    try {
      final result = await api.fetchAreas();

      if (!mounted) return;

      setState(() {
        areas = result;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        areaError = 'Could not load cuisines.';
      });
    } finally {
      if (mounted) {
        setState(() {
          areasLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    controller.dispose();
    super.dispose();
  }

  void scheduleSearch(String text) {
    debounce?.cancel();
    ++searchVersion;

    setState(() {
      selectedArea = null;
      meals = [];
      searched = text.trim().isNotEmpty;
      loading = searched;
      error = null;
    });

    if (text.trim().isEmpty) return;

    debounce = Timer(
      const Duration(milliseconds: 400),
      () => search(text),
    );
  }

  Future<void> search(String text) async {
    final query = text.trim();

    if (query.isEmpty) return;

    final version = ++searchVersion;

    setState(() {
      selectedArea = null;
      loading = true;
      searched = true;
      error = null;
    });

    try {
      final result = await api.searchMeals(query);

      if (mounted && version == searchVersion) {
        setState(() {
          meals = result;
        });
      }
    } catch (_) {
      if (mounted && version == searchVersion) {
        setState(() {
          error = 'Search failed. Check your internet connection.';
        });
      }
    } finally {
      if (mounted && version == searchVersion) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> filterByArea(String? area) async {
    debounce?.cancel();
    final version = ++searchVersion;

    controller.clear();

    setState(() {
      selectedArea = area;
      meals = [];
      error = null;
      searched = area != null;
      loading = area != null;
    });

    if (area == null) return;

    try {
      final result = await api.fetchMealsByArea(area);

      if (mounted && version == searchVersion) {
        setState(() {
          meals = result;
        });
      }
    } catch (_) {
      if (mounted && version == searchVersion) {
        setState(() {
          error = 'Could not load meals. Please retry.';
        });
      }
    } finally {
      if (mounted && version == searchVersion) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void retry() {
    if (selectedArea != null) {
      filterByArea(selectedArea);
    } else {
      search(controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: controller,
            onChanged: scheduleSearch,
            onSubmitted: (text) {
              debounce?.cancel();
              search(text);
            },
            decoration: InputDecoration(
              hintText: 'Search for a meal',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  controller.clear();
                  scheduleSearch('');
                },
                icon: const Icon(Icons.clear),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: areasLoading
              ? const LinearProgressIndicator()
              : areaError != null
                  ? TextButton.icon(
                      onPressed: loadAreas,
                      icon: const Icon(Icons.refresh),
                      label: Text('$areaError Retry'),
                    )
                  : InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Filter by cuisine',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.public),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedArea,
                          isExpanded: true,
                          hint: const Text('All cuisines'),
                          items: areas.map((area) {
                            return DropdownMenuItem<String>(
                              value: area,
                              child: Text(area),
                            );
                          }).toList(),
                          onChanged: filterByArea,
                        ),
                      ),
                    ),
        ),
        if (selectedArea != null)
          TextButton.icon(
            onPressed: () => filterByArea(null),
            icon: const Icon(Icons.clear),
            label: const Text('Clear cuisine filter'),
          ),
        Expanded(
          child: loading
              ? const LoadingView()
              : error != null
                  ? MessageView(
                      message: error!,
                      retry: retry,
                    )
                  : !searched
                      ? const MessageView(
                          message: 'Search for a meal or select a cuisine.',
                        )
                      : meals.isEmpty
                          ? MessageView(
                              message: selectedArea != null
                                  ? 'No meals found for $selectedArea cuisine. Please try another cuisine.'
                                  : 'No meals found. Try another search.',
                            )
                          : ListView.builder(
                              itemCount: meals.length,
                              itemBuilder: (_, i) => MealCard(
                                meal: meals[i],
                                favoriteIds: widget.favoriteIds,
                                onToggleFavorite: widget.onToggleFavorite,
                              ),
                            ),
        ),
      ],
    );
  }
}
