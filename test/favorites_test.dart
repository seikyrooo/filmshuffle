import 'package:filmshuffle/models/movie.dart';
import 'package:filmshuffle/providers/favorite_provider.dart';
import 'package:filmshuffle/services/favorite_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const MovieKey dune = (type: MediaType.movie, id: 438631);
const MovieKey dark = (type: MediaType.tv, id: 70523);

/// A film and a series with the same number.
const MovieKey film = (type: MediaType.movie, id: 70523);

void main() {
  late BrowserFavorites browser;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    browser = BrowserFavorites(await SharedPreferences.getInstance());
    container = ProviderContainer.test(
      overrides: [browserFavoritesProvider.overrideWithValue(browser)],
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
}
