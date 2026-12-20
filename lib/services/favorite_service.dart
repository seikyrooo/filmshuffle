import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie.dart';

/// Where favourites are kept. Only the keys are stored, the rest comes fresh from TMDB.
abstract interface class FavoriteStore {
  /// Newest first. Sends the current list right away and again after every change.
  Stream<List<MovieKey>> watch();

  Future<void> add(MovieKey key);
  Future<void> remove(MovieKey key);
}

/// Favourites of a guest, in the storage of this browser.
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

/// Favourites of an account, in Firestore. firestore.rules keeps them private.
class FirestoreFavorites implements FavoriteStore {
  FirestoreFavorites(this._firestore, this._userId);

  final FirebaseFirestore _firestore;
  final String _userId;

  CollectionReference<Map<String, dynamic>> get _favorites =>
      _firestore.collection('favorites');

  DocumentReference<Map<String, dynamic>> _document(MovieKey key) =>
      _favorites.doc(switch (key.type) {
        MediaType.movie => '${_userId}_${key.id}',
        MediaType.tv => '${_userId}_tv_${key.id}',
      });

  @override
  Stream<List<MovieKey>> watch() => _favorites
      .where('userId', isEqualTo: _userId)
      .snapshots()
      .map((snapshot) {
        final items = [for (final document in snapshot.docs) document.data()];
        // The server fills in the time, until then it is null: added just now.
        DateTime added(Map<String, dynamic> item) =>
            (item['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        items.sort((a, b) => added(b).compareTo(added(a)));
        return [
          for (final item in items)
            (
              type: item['type'] == 'tv' ? MediaType.tv : MediaType.movie,
              id: item['movieId'] as int,
            ),
        ];
      });

  @override
  Future<void> add(MovieKey key) => _document(key).set({
    'userId': _userId,
    'movieId': key.id,
    'type': key.type.name,
    'addedAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> remove(MovieKey key) => _document(key).delete();
}
