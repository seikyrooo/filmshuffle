import 'dart:async';

import 'package:filmshuffle/models/movie.dart';
import 'package:filmshuffle/services/auth_service.dart';
import 'package:filmshuffle/services/favorite_service.dart';

/// Stands in for Firestore.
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

/// Stands in for Firebase Authentication. Accepts the password "rahasia123".
class FakeAuth implements AuthService {
  final _accounts = StreamController<Account?>.broadcast();
  Account? _account;
  final registered = <String>[];
  final resets = <String>[];

  void become(Account? account) => _accounts.add(_account = account);

  @override
  Stream<Account?> get changes => Stream.multi((listener) {
    listener.add(_account);
    final subscription = _accounts.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'rahasia123') {
      throw const AuthProblem('Email atau password salah.');
    }
    become((id: 'a', email: email));
  }

  @override
  Future<void> register(String email, String password) async =>
      registered.add(email);

  @override
  Future<void> resetPassword(String email) async => resets.add(email);

  @override
  Future<void> signOut() async => become(null);
}
