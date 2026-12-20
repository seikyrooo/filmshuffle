import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/movie_providers.dart';

class ShuffleButton extends ConsumerWidget {
  const ShuffleButton({super.key, this.onPressed});

  /// Runs before the shuffle starts, to close a sheet or scroll to the film strip.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(shuffleProvider.select((state) => state.busy));
    return FilledButton.icon(
      onPressed: busy
          ? null
          : () {
              onPressed?.call();
              ref.read(shuffleProvider.notifier).spin();
            },
      icon: const Icon(Icons.shuffle, size: 20),
      label: Text(busy ? 'Mengacak…' : 'Acak film'),
    );
  }
}
