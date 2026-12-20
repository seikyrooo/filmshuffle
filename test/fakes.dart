import 'dart:async';

import 'package:filmshuffle/models/movie.dart';
import 'package:filmshuffle/services/favorite_service.dart';

/// Favourites that can be made to fail.
class MemoryFavorites implements FavoriteStore {
  final _keys = <MovieKey>[];
  final _changes = StreamController<List<MovieKey>>.broadcast();

  /// Every write fails from now on.
  var broken = false;

  @override
  Stream<List<MovieKey>> watch() => Stream.multi((listener) {
    listener.add([..._keys]);
    final subscription = _changes.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<void> add(MovieKey key) async {
    if (broken) throw Exception('permission-denied');
    _keys.insert(0, key);
    _changes.add([..._keys]);
  }

  @override
  Future<void> remove(MovieKey key) async {
    if (broken) throw Exception('permission-denied');
    _keys.remove(key);
    _changes.add([..._keys]);
  }
}
