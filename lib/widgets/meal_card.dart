import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import '../screens/meal_detail_screen.dart';
import 'load_state.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final Set<String> favoriteIds;
  final Future<bool> Function(String) onToggleFavorite;

  const MealCard({super.key, required this.meal, required this.favoriteIds, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.all(8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: RecipeImage(url: meal.imageUrl, width: 72, height: 72),
      ),
      title: Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: meal.area.isEmpty ? null : Text(meal.area),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          mealId: meal.id,
          favoriteIds: favoriteIds,
          onToggleFavorite: onToggleFavorite,
        ),
      )),
    ),
  );
}
