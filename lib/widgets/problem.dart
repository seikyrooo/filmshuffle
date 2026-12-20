import 'package:material_ui/material_ui.dart';

import '../data/tmdb_service.dart';
import '../theme.dart';

/// Says what went wrong, and offers to try again.
class Problem extends StatelessWidget {
  const Problem(this.error, {super.key, required this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  static String describe(Object error) => switch (error) {
    TmdbException(status: 401) =>
      'TMDB menolak key server ini. Cek TMDB_API_KEY.',
    TmdbException(status: 404) => 'Judul ini tidak ada di TMDB.',
    TmdbException(status: null) =>
      'Tidak bisa terhubung. Cek koneksi internetmu.',
    _ => 'Data film gagal diambil.',
  };

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 16,
    runSpacing: 8,
    children: [
      Text(describe(error), style: const TextStyle(color: Palette.muted)),
      OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
    ],
  );
}
