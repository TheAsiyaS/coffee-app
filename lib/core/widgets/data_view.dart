import 'package:material_ui/material_ui.dart';

import '../bloc/data_state.dart';

/// Shows the loading, error, empty or loaded view for a list state.
class DataView<T> extends StatelessWidget {
  const DataView({
    required this.state,
    required this.builder,
    required this.onRetry,
    super.key,
    this.emptyMessage = 'Nothing to show yet.',
  });

  final DataState<List<T>> state;
  final Widget Function(BuildContext context, List<T> items) builder;
  final VoidCallback onRetry;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      LoadStatus.initial ||
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.failure => MessageView(
        icon: Icons.cloud_off,
        message: state.errorMessage ?? '',
        onRetry: onRetry,
      ),
      LoadStatus.success =>
        (state.data ?? const []).isEmpty
            ? MessageView(icon: Icons.coffee_outlined, message: emptyMessage)
            : builder(context, state.data!),
    };
  }
}

/// A centred icon and message, with an optional retry button.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.message,
    super.key,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
