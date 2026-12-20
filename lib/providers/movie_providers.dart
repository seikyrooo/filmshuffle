import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/shuffler.dart';
import '../data/tmdb_service.dart';
import '../models/film_filter.dart';
import '../models/movie.dart';

final tmdbProvider = Provider<TmdbService>(
  (ref) => TmdbService(http.Client(), Uri.base.resolve('/tmdb/')),
);

final filterProvider = NotifierProvider<FilterNotifier, FilmFilter>(
  FilterNotifier.new,
);

class FilterNotifier extends Notifier<FilmFilter> {
  @override
  FilmFilter build() => const FilmFilter();

  void change(FilmFilter filter) => state = filter;
}

final popularProvider = FutureProvider<List<Movie>>(
  (ref) async => (await ref.watch(tmdbProvider).popular()).movies,
);

/// The best known titles that match the filter.
final matchesProvider = FutureProvider.autoDispose<List<Movie>>(
  (ref) async =>
      (await ref.watch(tmdbProvider).discover(ref.watch(filterProvider)))
          .movies,
);

final movieProvider = FutureProvider.family<Movie, MovieKey>(
  (ref, key) => ref.watch(tmdbProvider).movie(key),
);

final detailsProvider = FutureProvider.family<MovieDetails, MovieKey>(
  (ref, key) => ref.watch(tmdbProvider).details(key),
);

enum ShufflePhase { loading, spinning, done, nothing, failed }

class ShuffleState {
  const ShuffleState(this.phase, this.shuffle, [this.error]);

  final ShufflePhase phase;

  /// The last pick. It stays while the next one is on its way.
  final Shuffle? shuffle;
  final TmdbException? error;

  bool get busy =>
      phase == ShufflePhase.loading || phase == ShufflePhase.spinning;
}

final shuffleProvider = NotifierProvider<ShuffleNotifier, ShuffleState>(
  ShuffleNotifier.new,
);

class ShuffleNotifier extends Notifier<ShuffleState> {
  late Shuffler _shuffler;

  @override
  ShuffleState build() {
    _shuffler = Shuffler(ref.watch(tmdbProvider));
    Future.microtask(_pick);
    return const ShuffleState(ShufflePhase.loading, null);
  }

  Future<void> spin() async {
    if (state.busy) return;
    state = ShuffleState(ShufflePhase.loading, state.shuffle);
    await _pick();
  }

  Future<void> _pick() async {
    final previous = state.shuffle;
    try {
      final next = await _shuffler.next(ref.read(filterProvider));
      if (!ref.mounted) return;
      state = next == null
          ? ShuffleState(ShufflePhase.nothing, previous)
          : ShuffleState(ShufflePhase.spinning, next);
    } on TmdbException catch (error) {
      if (!ref.mounted) return;
      state = ShuffleState(ShufflePhase.failed, previous, error);
    }
  }

  /// Called by the film strip when it has come to a stop.
  void landed() => state = ShuffleState(ShufflePhase.done, state.shuffle);
}
