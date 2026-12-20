import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../theme.dart';
import 'movie_card.dart';
import 'page_frame.dart';
import 'problem.dart';

/// A heading with one row of titles. Wide screens show as many as fit, phones scroll sideways.
class MovieRow extends StatelessWidget {
  const MovieRow({
    super.key,
    required this.title,
    required this.movies,
    required this.emptyText,
    required this.path,
    required this.onRetry,
  });

  final String title;
  final AsyncValue<List<Movie>> movies;
  final String emptyText;

  /// The page that lists all of them.
  final String path;
  final VoidCallback onRetry;

  /// No row shows more than this.
  static const most = 12;

  static const _gap = 16.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 48),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageFrame(
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: display(28)),
                ),
              ),
              if (movies.value?.isNotEmpty ?? false)
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, path),
                  child: const Text('Lihat semua'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) => switch (movies) {
            AsyncValue(:final value?) when value.isEmpty => PageFrame(
              child: Text(
                emptyText,
                style: const TextStyle(color: Palette.muted),
              ),
            ),
            AsyncValue(:final value?) =>
              constraints.maxWidth < phoneLayout
                  ? _scroll(value)
                  : PageFrame(child: _fit(value)),
            AsyncError() => PageFrame(
              child: Problem(movies.error!, onRetry: onRetry),
            ),
            _ => SizedBox(height: MovieCard.heightFor(context, 140)),
          },
        ),
      ],
    ),
  );

  Widget _scroll(List<Movie> movies) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: PageFrame.inset(0)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        for (final movie in movies.take(most)) MovieCard(movie, width: 140),
      ],
    ),
  );

  Widget _fit(List<Movie> movies) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = MovieColumns.of(constraints.maxWidth, gap: _gap);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          for (final movie in movies.take(columns.count))
            MovieCard(movie, width: columns.width),
        ],
      );
    },
  );
}

/// How many cards fit next to each other, and how wide they become.
class MovieColumns {
  const MovieColumns._(this.count, this.width);

  factory MovieColumns.of(double available, {required double gap}) {
    final ideal = available < phoneLayout ? 140 : 168;
    final count = ((available + gap) / (ideal + gap)).floor().clamp(
      2,
      MovieRow.most,
    );
    return MovieColumns._(count, (available - (count - 1) * gap) / count);
  }

  final int count;
  final double width;
}
