import 'package:material_ui/material_ui.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

class MessageView extends StatelessWidget {
  final String message;
  final VoidCallback? retry;
  const MessageView({super.key, required this.message, this.retry});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.info_outline, size: 42),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        if (retry != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: retry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ],
      ]),
    ),
  );
}

class RecipeImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  const RecipeImage({super.key, required this.url, this.width, this.height});
  @override
  Widget build(BuildContext context) => Image.network(
    url,
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant, size: 38),
    ),
  );
}
