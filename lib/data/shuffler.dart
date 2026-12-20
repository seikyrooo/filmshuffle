import 'dart:math';

import '../models/film_filter.dart';
import '../models/movie.dart';
import 'tmdb_service.dart';

/// The picked title, and some others from the same list for the film strip.
class Shuffle {
  const Shuffle(this.pick, this.others);

  final Movie pick;
  final List<Movie> others;
}

/// Picks a random title out of everything that matches a filter.
class Shuffler {
  Shuffler(this._tmdb, [Random? random]) : _random = random ?? Random();

  final TmdbService _tmdb;
  final Random _random;

  /// Titles that enough people liked come first. The bar drops when a filter leaves too few of them.
  static const _bars = [
    (votes: 200, rating: 6.0),
    (votes: 20, rating: 5.0),
    (votes: 0, rating: 0.0),
  ];
  static const _enough = 20;

  /// Recent picks, so the same title does not come back right away.
  final _seen = <MovieKey>[];
  static const _memory = 40;

  /// Returns null when nothing matches.
  Future<Shuffle?> next(FilmFilter filter) async {
    final (:bar, :first) = await _firstPage(filter);
    if (first.movies.isEmpty) return null;

    for (var attempt = 0; attempt < 3; attempt++) {
      final number = 1 + _random.nextInt(first.totalPages);
      final page = number == 1
          ? first
          : await _tmdb.discover(
              filter,
              page: number,
              minVotes: bar.votes,
              minRating: bar.rating,
            );
      final fresh = [
        for (final movie in page.movies)
          if (!_seen.contains(movie.key)) movie,
      ];
      if (fresh.isNotEmpty) return _pick(fresh, page.movies);
    }

    // Everything was shown already. Start over, but not with the title on screen.
    final last = _seen.lastOrNull;
    _seen.clear();
    final rest = [
      for (final movie in first.movies)
        if (movie.key != last) movie,
    ];
    return _pick(rest.isEmpty ? first.movies : rest, first.movies);
  }

  Future<({({int votes, double rating}) bar, MoviePage first})> _firstPage(
    FilmFilter filter,
  ) async {
    for (final bar in _bars) {
      final page = await _tmdb.discover(
        filter,
        minVotes: bar.votes,
        minRating: bar.rating,
      );
      if (page.totalResults >= _enough || bar == _bars.last) {
        return (bar: bar, first: page);
      }
    }
    throw StateError('unreachable');
  }

  Shuffle _pick(List<Movie> candidates, List<Movie> page) {
    final pick = candidates[_random.nextInt(candidates.length)];
    _seen.add(pick.key);
    if (_seen.length > _memory) _seen.removeAt(0);
    final others = [
      for (final movie in page)
        if (movie.key != pick.key && movie.posterPath != null) movie,
    ]..shuffle(_random);
    return Shuffle(pick, others.take(8).toList());
  }
}
