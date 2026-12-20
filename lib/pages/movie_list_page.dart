import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import '../theme.dart';
import '../widgets/movie_grid.dart';
import '../widgets/navbar.dart';

/// A list that keeps growing while scrolling.
class MovieListPage extends ConsumerWidget {
  const MovieListPage({super.key, required this.title, required this.load});

  final String title;
  final Future<MoviePage> Function(WidgetRef ref, int page) load;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const NavBar(),
          Expanded(
            child: MovieGrid(
              header: PageTitle(title),
              load: (page) => load(ref, page),
              emptyText: 'Tidak ada film di sini.',
            ),
          ),
        ],
      ),
    ),
  );
}

class FavoriteListPage extends ConsumerStatefulWidget {
  const FavoriteListPage({super.key});

  @override
  ConsumerState<FavoriteListPage> createState() => _FavoriteListPageState();
}

class _FavoriteListPageState extends ConsumerState<FavoriteListPage> {
  static const _step = 20;

  var _count = _step;

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(favoritesProvider).value?.length ?? 0;
    final movies = ref.watch(favoriteMoviesProvider(_count));
    // What is there stays in place while the next ones load.
    final before = ref.watch(favoriteMoviesProvider(_count - _step));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const NavBar(),
            Expanded(
              child: GrowingMovieList(
                header: const PageTitle('Favoritku'),
                movies: movies.value ?? before.value ?? const [],
                loading: movies.isLoading && !movies.hasValue,
                error: movies.error,
                emptyText:
                    'Belum ada. Tekan hati di poster untuk menyimpan film.',
                onMore: movies.hasError
                    ? () => ref.read(favoritesProvider.notifier).retry(_count)
                    : _count < total
                    ? () => setState(() => _count += _step)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.back = true});

  final String text;
  final bool back;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 24),
    child: Row(
      spacing: 8,
      children: [
        if (back) const BackButton(),
        Expanded(
          child: Semantics(header: true, child: Text(text, style: display(36))),
        ),
      ],
    ),
  );
}
