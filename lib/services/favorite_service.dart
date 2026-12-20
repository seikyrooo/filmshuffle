import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie.dart';

/// Where favourites are kept. Only the keys are stored, the rest comes fresh from TMDB.
abstract interface class FavoriteStore {
  /// Newest first. Sends the current list right away and again after every change.
  Stream<List<MovieKey>> watch();

  Future<void> add(MovieKey key);
  Future<void> remove(MovieKey key);
}

/// Favourites in the storage of this browser.
class BrowserFavorites implements FavoriteStore {
  BrowserFavorites(this._preferences);

  static const _name = 'favorites';

  final SharedPreferences _preferences;
  final _changes = StreamController<List<MovieKey>>.broadcast();

  List<MovieKey> get _keys => [
    for (final text in _preferences.getStringList(_name) ?? const <String>[])
      ?_parse(text),
  ];

  @override
  Stream<List<MovieKey>> watch() => Stream.multi((listener) {
    listener.add(_keys);
    final subscription = _changes.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<void> add(MovieKey key) => _save([
    key,
    for (final other in _keys)
      if (other != key) other,
  ]);

  @override
  Future<void> remove(MovieKey key) => _save([
    for (final other in _keys)
      if (other != key) other,
  ]);

  Future<void> _save(List<MovieKey> keys) async {
    await _preferences.setStringList(_name, [
      for (final key in keys) '${key.type.name}/${key.id}',
    ]);
    _changes.add(keys);
  }

  static MovieKey? _parse(String text) {
    final [type, ...rest] = text.split('/');
    final id = int.tryParse(rest.firstOrNull ?? '');
    if (id == null) return null;
    return (type: type == 'tv' ? MediaType.tv : MediaType.movie, id: id);
  }
}
