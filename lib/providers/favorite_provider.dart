import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tmdb_service.dart';
import '../models/movie.dart';
import '../services/auth_service.dart';
import '../services/favorite_service.dart';
import 'auth_provider.dart';
import 'movie_providers.dart';

/// Set in main(), because opening the browser's storage takes a moment.
final browserFavoritesProvider = Provider<FavoriteStore>(
  (ref) => throw UnimplementedError(),
);

final accountFavoritesProvider = Provider<FavoriteStore Function(Account)>(
  (ref) =>
      (account) => FirestoreFavorites(FirebaseFirestore.instance, account.id),
);

/// One list for the whole app, so every heart on the page agrees.
final favoritesProvider =
    StreamNotifierProvider<FavoritesNotifier, List<MovieKey>>(
      FavoritesNotifier.new,
    );

class FavoritesNotifier extends StreamNotifier<List<MovieKey>> {
  late FavoriteStore _store;

  @override
  Stream<List<MovieKey>> build() async* {
    final browser = ref.watch(browserFavoritesProvider);
    final openAccount = ref.watch(accountFavoritesProvider);
    final account = await ref.watch(accountProvider.future);

    _store = browser;
    if (account != null) {
      _store = openAccount(account);
      // What was saved before signing in moves along, oldest first to keep the order.
      final saved = await browser.watch().first;
      for (final key in saved.reversed) {
        await _store.add(key);
        await browser.remove(key);
      }
    }
    yield* _store.watch();
  }

  Future<void> toggle(MovieKey key) => state.value?.contains(key) ?? false
      ? _store.remove(key)
      : _store.add(key);

  /// Asks again for what failed to load: the list itself, or some of its newest titles.
  void retry(int limit) {
    if (state.hasError) return ref.invalidateSelf();
    for (final key in state.value?.take(limit) ?? const <MovieKey>[]) {
      if (ref.read(movieProvider(key)).hasError) {
        ref.invalidate(movieProvider(key));
      }
    }
  }
}

/// The newest favourites, as many as asked for. Each of them is a request to TMDB, so nobody should ask for all.
final favoriteMoviesProvider = FutureProvider.family<List<Movie>, int>((
  ref,
  limit,
) async {
  final keys = await ref.watch(favoritesProvider.future);
  final movies = await Future.wait([
    for (final key in keys.take(limit))
      _orNull(ref.watch(movieProvider(key).future)),
  ]);
  return movies.nonNulls.toList();
});

/// TMDB removes titles now and then. One of those should not hide the others.
Future<Movie?> _orNull(Future<Movie> movie) async {
  try {
    return await movie;
  } on TmdbException catch (error) {
    if (error.status == 404) return null;
    rethrow;
  }
}
