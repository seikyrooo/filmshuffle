import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import '../theme.dart';

/// A heart on a poster, or a labelled button next to other buttons.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton(this.movie, {super.key}) : _labelled = false;
  const FavoriteButton.labelled(this.movie, {super.key}) : _labelled = true;

  final Movie movie;
  final bool _labelled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      favoritesProvider.select(
        (keys) => keys.value?.contains(movie.key) ?? false,
      ),
    );
    final icon = Icon(
      saved ? Icons.favorite : Icons.favorite_border,
      size: 20,
      color: saved ? Palette.red : null,
    );
    Future<void> toggle() async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(favoritesProvider.notifier).toggle(movie.key);
      } on Exception {
        messenger.showSnackBar(
          const SnackBar(content: Text('Favorit gagal disimpan. Coba lagi.')),
        );
      }
    }

    if (_labelled) {
      return OutlinedButton.icon(
        onPressed: toggle,
        icon: icon,
        label: Text(saved ? 'Tersimpan' : 'Simpan'),
      );
    }
    return IconButton(
      onPressed: toggle,
      icon: icon,
      tooltip: saved
          ? 'Hapus ${movie.title} dari favorit'
          : 'Simpan ${movie.title} ke favorit',
      style: IconButton.styleFrom(
        backgroundColor: Palette.ink.withValues(alpha: .75),
        foregroundColor: Palette.text,
      ),
    );
  }
}
