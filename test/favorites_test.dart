import 'package:filmshuffle/models/movie.dart';
import 'package:filmshuffle/providers/auth_provider.dart';
import 'package:filmshuffle/providers/favorite_provider.dart';
import 'package:filmshuffle/services/favorite_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

const MovieKey dune = (type: MediaType.movie, id: 438631);
const MovieKey dark = (type: MediaType.tv, id: 70523);

/// A film and a series with the same number.
const MovieKey film = (type: MediaType.movie, id: 70523);

void main() {
  late BrowserFavorites browser;
  late MemoryFavorites account;
  late FakeAuth auth;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    browser = BrowserFavorites(await SharedPreferences.getInstance());
    account = MemoryFavorites();
    auth = FakeAuth();
    container = ProviderContainer.test(
      overrides: [
        browserFavoritesProvider.overrideWithValue(browser),
        accountFavoritesProvider.overrideWithValue((_) => account),
        authServiceProvider.overrideWithValue(auth),
      ],
    );
    container.listen(favoritesProvider, (_, _) {});
  });

  Future<List<MovieKey>?> favorites() async {
    await pumpEventQueue();
    return container.read(favoritesProvider).value;
  }

  Future<void> toggle(MovieKey key) async {
    await container.read(favoritesProvider.notifier).toggle(key);
    await pumpEventQueue();
  }

  test('a guest keeps favourites in the browser, newest first', () async {
    expect(await favorites(), isEmpty);
    await toggle(dune);
    await toggle(dark);
    expect(await favorites(), [dark, dune]);

    final reopened = BrowserFavorites(await SharedPreferences.getInstance());
    expect(await reopened.watch().first, [dark, dune]);

    await toggle(dark);
    expect(await favorites(), [dune]);
  });

  test('a film and a series with the same number are two things', () async {
    await favorites();
    await toggle(film);
    await toggle(dark);
    await toggle(film);
    expect(await favorites(), [dark]);
  });

  test('unreadable entries in the storage are skipped', () async {
    SharedPreferences.setMockInitialValues({
      'favorites': ['movie/1', 'tv/x', '', 'movie/2'],
    });
    final store = BrowserFavorites(await SharedPreferences.getInstance());
    expect((await store.watch().first).map((key) => key.id), [1, 2]);
  });

  test('signing in takes the favourites of the guest along', () async {
    await favorites();
    await toggle(dune);
    await toggle(dark);
    await account.add(film);

    auth.become((id: 'a', email: 'a@example.com'));
    expect(await favorites(), [dark, dune, film]);
    expect(await browser.watch().first, isEmpty);

    auth.become(null);
    expect(await favorites(), isEmpty);
  });

  test('nothing is lost when the account can not be written', () async {
    await favorites();
    await toggle(dune);
    account.broken = true;

    auth.become((id: 'a', email: 'a@example.com'));
    await pumpEventQueue();
    expect(container.read(favoritesProvider).hasError, isTrue);
    expect(await browser.watch().first, [dune]);
  });
}
