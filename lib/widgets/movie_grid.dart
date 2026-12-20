import 'package:material_ui/material_ui.dart';

import '../data/tmdb_service.dart';
import '../models/movie.dart';
import '../theme.dart';
import 'movie_card.dart';
import 'movie_row.dart';
import 'page_frame.dart';
import 'problem.dart';

/// A page that keeps loading titles while the visitor scrolls down.
class MovieGrid extends StatefulWidget {
  const MovieGrid({
    super.key,
    required this.load,
    required this.header,
    required this.emptyText,
  });

  final Future<MoviePage> Function(int page) load;
  final Widget header;
  final String emptyText;

  @override
  State<MovieGrid> createState() => _MovieGridState();
}

class _MovieGridState extends State<MovieGrid> {
  /// By key, because a title can move to the next page while someone is reading this one.
  final _movies = <MovieKey, Movie>{};
  var _page = 0;
  var _lastPage = 1;
  var _loading = false;
  TmdbException? _error;

  Future<void> _loadMore() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.load(_page + 1);
      if (!mounted) return;
      _page++;
      _lastPage = result.totalPages;
      for (final movie in result.movies) {
        _movies[movie.key] = movie;
      }
    } on TmdbException catch (error) {
      if (!mounted) return;
      _error = error;
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => GrowingMovieList(
    header: widget.header,
    movies: [..._movies.values],
    loading: _loading,
    error: _error,
    emptyText: widget.emptyText,
    onMore: _page < _lastPage ? _loadMore : null,
  );
}

/// Titles with their state below them: loading, failed, or none at all.
class GrowingMovieList extends StatefulWidget {
  const GrowingMovieList({
    super.key,
    required this.header,
    required this.movies,
    required this.loading,
    required this.error,
    required this.emptyText,
    required this.onMore,
  });

  final Widget header;
  final List<Movie> movies;
  final bool loading;
  final Object? error;
  final String emptyText;

  /// Called near the end of the list, and by the button after an error. Null once everything is there.
  final VoidCallback? onMore;

  @override
  State<GrowingMovieList> createState() => _GrowingMovieListState();
}

class _GrowingMovieListState extends State<GrowingMovieList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_check);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _check() {
    if (widget.loading || widget.error != null) return;
    if (_scroll.position.extentAfter < 900) widget.onMore?.call();
  }

  @override
  Widget build(BuildContext context) {
    // A large screen can have room left, with nothing to scroll.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverToBoxAdapter(child: PageFrame(child: widget.header)),
        SliverMovies(widget.movies),
        SliverToBoxAdapter(
          child: PageFrame(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _footer(),
            ),
          ),
        ),
      ],
    );
  }

  Widget? _footer() {
    if (widget.loading) return const Center(child: CircularProgressIndicator());
    if (widget.error case final error?) {
      return Problem(error, onRetry: widget.onMore);
    }
    if (widget.movies.isEmpty && widget.onMore == null) {
      return Text(
        widget.emptyText,
        style: const TextStyle(color: Palette.muted),
      );
    }
    return null;
  }
}

/// Cards in as many columns as fit.
class SliverMovies extends StatelessWidget {
  const SliverMovies(this.movies, {super.key});

  static const _gap = 16.0;

  final List<Movie> movies;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final inset = PageFrame.inset(constraints.crossAxisExtent);
      final columns = MovieColumns.of(
        constraints.crossAxisExtent - 2 * inset,
        gap: _gap,
      );
      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns.count,
            crossAxisSpacing: _gap,
            mainAxisSpacing: 24,
            mainAxisExtent: MovieCard.heightFor(context, columns.width),
          ),
          itemCount: movies.length,
          itemBuilder: (context, i) =>
              MovieCard(movies[i], width: columns.width),
        ),
      );
    },
  );
}
