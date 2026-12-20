import 'package:filmshuffle/app.dart';
import 'package:filmshuffle/focus.dart';
import 'package:filmshuffle/models/movie.dart';
import 'package:filmshuffle/providers/auth_provider.dart';
import 'package:filmshuffle/providers/favorite_provider.dart';
import 'package:filmshuffle/providers/movie_providers.dart';
import 'package:filmshuffle/widgets/film_strip.dart';
import 'package:filmshuffle/widgets/movie_card.dart';
import 'package:filmshuffle/widgets/single_recommendation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_tmdb.dart';
import 'fakes.dart';

const phone = Size(360, 640);
const tablet = Size(768, 1024);
const desktop = Size(1440, 900);

/// Enough of TMDB for every page.
FakeTmdb sampleTmdb() => FakeTmdb({
  'trending/movie/week': (_) => listOf([
    film(1, 'Sore', more: {'release_date': ''}),
    film(2, 'Jumbo'),
    film(3, 'A title that is so long that it needs more than one or two lines'),
    for (var i = 4; i < 14; i++) film(i, 'Popular $i'),
  ]),
  'discover/movie': (query) => query['with_genres'] == '27'
      ? listOf([film(50, 'Pengabdi Setan')])
      : query['primary_release_year'] != null
      ? listOf([])
      : listOf([film(20, 'Parasite'), film(21, 'Okja')]),
  'discover/tv': (_) => listOf([
    {'id': 70, 'name': 'Dark', 'first_air_date': '2017-12-01'},
  ]),
  'search/multi': (_) => listOf([
    film(30, 'Interstellar', more: {'media_type': 'movie'}),
    {
      'media_type': 'person',
      'id': 525,
      'name': 'Christopher Nolan',
      'known_for': [
        film(31, 'Inception', more: {'media_type': 'movie'}),
      ],
    },
  ]),
  for (final (id, title) in [
    (1, 'Sore'),
    (2, 'Jumbo'),
    (20, 'Parasite'),
    (21, 'Okja'),
    (50, 'Pengabdi Setan'),
  ])
    'movie/$id': (_) => film(
      id,
      title,
      more: {
        'runtime': 133,
        'genres': [
          {'id': 35, 'name': 'Comedy'},
        ],
        'translations': {
          'translations': [
            {
              'iso_639_1': 'id',
              'data': {'overview': 'Sinopsis $title. ' * 20},
            },
          ],
        },
        'credits': {
          'crew': [
            {'job': 'Director', 'name': 'Bong Joon Ho'},
          ],
          'cast': [
            {'name': 'Song Kang-ho'},
          ],
        },
        'videos': {
          'results': [
            {
              'site': 'YouTube',
              'type': 'Trailer',
              'official': true,
              'iso_639_1': 'en',
              'key': 'abc',
            },
          ],
        },
      },
    ),
});

extension on WidgetTester {
  Future<void> open(
    FakeTmdb tmdb, {
    Size size = desktop,
    String path = '/',
    FakeAuth? auth,
    MemoryFavorites? favorites,
    double textScale = 1,
  }) async {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    platformDispatcher
      ..defaultRouteNameTestValue = path
      ..textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);

    await pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          tmdbProvider.overrideWithValue(tmdb.service),
          browserFavoritesProvider.overrideWithValue(
            favorites ?? MemoryFavorites(),
          ),
          accountFavoritesProvider.overrideWithValue((_) => MemoryFavorites()),
          authServiceProvider.overrideWithValue(auth),
        ],
        child: const FilmShuffleApp(),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> click(Finder finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }
}

/// The title is in a card twice as long as its poster is missing.
Finder card(String title) => find.byWidgetPredicate(
  (widget) => widget is MovieCard && widget.movie.title == title,
);

/// A field of the filter, by the label above it.
Finder menu(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InputDecorator));

Finder button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.bySubtype<ButtonStyleButton>(),
);

String picked(WidgetTester tester) => tester
    .widget<SingleRecommendation>(find.byType(SingleRecommendation))
    .movie
    .title;

void main() {
  testWidgets('shows a pick right away, and another one after a press', (
    tester,
  ) async {
    await tester.open(sampleTmdb());
    final first = picked(tester);
    expect(find.textContaining('Sinopsis $first'), findsOneWidget);
    expect(find.textContaining('2 jam 13 menit'), findsOneWidget);

    await tester.click(button('Acak film'));
    expect(picked(tester), isNot(first));
  });

  testWidgets('the button waits until the strip has stopped', (tester) async {
    await tester.open(sampleTmdb());
    await tester.tap(button('Acak film'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<ButtonStyleButton>(button('Mengacak…')).enabled,
      isFalse,
    );
    await tester.pumpAndSettle();
    expect(button('Acak film'), findsOneWidget);
  });

  testWidgets('the strip does not run when animations are turned off', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.open(sampleTmdb());
    await tester.tap(button('Acak film'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(button('Acak film'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('the Tab key finishes the filter before the film', (
    tester,
  ) async {
    await tester.open(sampleTmdb());
    final columns = <String>[];
    while (columns.where((column) => column == 'film').length < 3) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus!.rect;
      if (focus.top > 90) columns.add(focus.left < 480 ? 'filter' : 'film');
    }
    // Seven kinds, three menus, streaming and the button.
    expect(columns, [...List.filled(12, 'filter'), ...List.filled(3, 'film')]);
  });

  testWidgets('marks the focus of the keyboard, not of a click', (
    tester,
  ) async {
    markFocusForKeyboardOnly();
    await tester.open(sampleTmdb());
    double line() {
      final material = tester.widget<Material>(
        find.descendant(of: button('Detail'), matching: find.byType(Material)),
      );
      return (material.shape! as OutlinedBorder).side.width;
    }

    // What the browser does after a click.
    final detail = Focus.of(tester.element(find.text('Detail')));
    detail.requestFocus();
    await tester.pumpAndSettle();
    expect(line(), 1);

    detail.unfocus();
    await tester.pump();
    while (!detail.hasFocus) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(line(), 2);
  });

  testWidgets('a filter counts for the shuffle and for the list below', (
    tester,
  ) async {
    final tmdb = sampleTmdb();
    await tester.open(tmdb);
    expect(find.text('Sesuai pilihanmu'), findsNothing);

    await tester.click(menu('Genre'));
    await tester.click(find.text('Horor').last);
    expect(find.text('Sesuai pilihanmu'), findsOneWidget);
    await tester.click(button('Acak film'));
    expect(picked(tester), 'Pengabdi Setan');

    await tester.click(find.byTooltip('Hapus semua filter'));
    expect(find.text('Sesuai pilihanmu'), findsNothing);
    expect(
      find.descendant(of: menu('Genre'), matching: find.text('Semua')),
      findsOneWidget,
    );
  });

  testWidgets('says so when nothing matches', (tester) async {
    await tester.open(sampleTmdb());
    await tester.click(menu('Tahun'));
    await tester.click(find.text('${DateTime.now().year}').last);
    await tester.click(button('Acak film'));
    expect(
      find.textContaining('Tidak ada yang cocok dengan pilihan ini. Coba'),
      findsOneWidget,
    );
  });

  testWidgets('every heart of a title changes together', (tester) async {
    await tester.open(sampleTmdb());
    final movie = picked(tester);
    await tester.click(button('Simpan'));
    expect(button('Tersimpan'), findsOneWidget);

    expect(card(movie), findsOneWidget, reason: 'in the row of favourites');
    await tester.click(find.byTooltip('Hapus $movie dari favorit').first);
    expect(button('Simpan'), findsOneWidget);
    expect(card(movie), findsNothing);
  });

  testWidgets('loads only the favourites someone looks at', (tester) async {
    final favorites = MemoryFavorites();
    for (var id = 1; id <= 70; id++) {
      await favorites.add((type: MediaType.movie, id: id));
    }
    final tmdb = FakeTmdb({
      for (var id = 1; id <= 70; id++)
        'movie/$id': (_) => id == 69 ? 404 : film(id, 'Film $id'),
    });
    int requests() =>
        tmdb.requests.where((uri) => uri.path.contains('/movie/')).length;

    await tester.open(tmdb, path: '/favorit', favorites: favorites);
    expect(requests(), lessThan(45));
    expect(card('Film 70'), findsOneWidget);
    expect(card('Film 69'), findsNothing, reason: 'TMDB removed it');

    await tester.dragUntilVisible(
      card('Film 1'),
      find.byType(CustomScrollView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(requests(), greaterThanOrEqualTo(70));

    await favorites.remove((type: MediaType.movie, id: 1));
    await tester.pumpAndSettle();
    expect(card('Film 1'), findsNothing);
    expect(card('Film 2'), findsOneWidget);
  });

  testWidgets('opens details from a link, with the home page behind it', (
    tester,
  ) async {
    await tester.open(sampleTmdb(), path: '/film/20');
    expect(find.text('Sutradara Bong Joon Ho', findRichText: true), findsOne);
    await tester.click(find.byTooltip('Tutup'));
    expect(find.byType(FilmStrip), findsOneWidget);
    expect(find.textContaining('Sutradara', findRichText: true), findsNothing);
  });

  testWidgets('a link to an unknown title says so', (tester) async {
    await tester.open(sampleTmdb(), path: '/film/999');
    expect(find.text('Judul ini tidak ada di TMDB.'), findsOneWidget);
  });

  testWidgets('plays a trailer', (tester) async {
    await tester.open(sampleTmdb());
    await tester.click(button('Trailer'));
    expect(find.text('YouTube abc'), findsOneWidget);
    await tester.click(find.byTooltip('Tutup trailer'));
    expect(find.text('YouTube abc'), findsNothing);
  });

  testWidgets('finds titles, and the films of a person', (tester) async {
    final tmdb = sampleTmdb();
    await tester.open(tmdb);
    await tester.enterText(find.byType(TextField), ' nolan ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(tmdb.queriesTo('search/multi').single['query'], 'nolan');
    expect(card('Interstellar'), findsOneWidget);
    expect(card('Inception'), findsOneWidget);

    await tester.click(find.text('Christopher Nolan'));
    expect(tmdb.queriesTo('discover/movie').last['with_people'], '525');
  });

  testWidgets('a lost connection can be tried again', (tester) async {
    var online = false;
    final good = sampleTmdb();
    final tmdb = FakeTmdb({
      for (final MapEntry(:key, :value) in good.answers.entries)
        key: (query) => online ? value(query) : 500,
    });
    await tester.open(tmdb);
    expect(find.text('Data film gagal diambil.'), findsNWidgets(2));

    online = true;
    await tester.click(button('Coba lagi').first);
    expect(find.byType(SingleRecommendation), findsOneWidget);
    await tester.click(button('Coba lagi').first);
    expect(card('Jumbo'), findsOneWidget);
  });

  testWidgets('favourites that failed to load can be tried again', (
    tester,
  ) async {
    final favorites = MemoryFavorites();
    for (var id = 1; id <= 3; id++) {
      await favorites.add((type: MediaType.movie, id: id));
    }
    var online = false;
    final tmdb = FakeTmdb({
      'movie/1': (_) => film(1, 'Sore'),
      'movie/2': (_) => online ? film(2, 'Jumbo') : 500,
      'movie/3': (_) => film(3, 'Okja'),
    });
    await tester.open(tmdb, path: '/favorit', favorites: favorites);
    expect(find.text('Data film gagal diambil.'), findsOneWidget);

    online = true;
    await tester.click(button('Coba lagi'));
    expect(card('Jumbo'), findsOneWidget);
    expect(tmdb.queriesTo('movie/1'), hasLength(1), reason: 'had worked');
    expect(tmdb.queriesTo('movie/2'), hasLength(2));
  });

  group('signing in', () {
    testWidgets('is not offered without a Firebase project', (tester) async {
      await tester.open(sampleTmdb());
      expect(button('Masuk'), findsNothing);
    });

    testWidgets('checks the form, reports problems, then shows the account', (
      tester,
    ) async {
      await tester.open(sampleTmdb(), auth: FakeAuth());
      await tester.click(button('Masuk'));
      final submit = button('Masuk').last;
      await tester.click(submit);
      expect(find.text('Isi alamat emailmu.'), findsOneWidget);
      expect(find.text('Isi passwordmu.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'budi@example.com',
      );
      final password = find.widgetWithText(TextFormField, 'Password');
      await tester.enterText(password, 'salah');
      await tester.click(submit);
      expect(find.text('Email atau password salah.'), findsOneWidget);

      await tester.enterText(password, 'rahasia123');
      await tester.click(submit);
      expect(find.byType(Dialog), findsNothing);
      await tester.click(find.byTooltip('Akun budi@example.com'));
      await tester.click(find.text('Keluar'));
      expect(button('Masuk'), findsOneWidget);
    });

    testWidgets('registering sends people to their inbox', (tester) async {
      final auth = FakeAuth();
      await tester.open(sampleTmdb(), auth: auth);
      await tester.click(button('Masuk'));
      await tester.click(button('Buat akun'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'budi@example.com',
      );
      final password = find.widgetWithText(TextFormField, 'Password');
      await tester.enterText(password, 'pendek');
      await tester.click(button('Daftar'));
      expect(find.text('Password minimal 8 karakter.'), findsOneWidget);
      expect(auth.registered, isEmpty);

      await tester.enterText(password, 'rahasia123');
      await tester.click(button('Daftar'));
      expect(auth.registered, ['budi@example.com']);
      expect(find.text('Cek emailmu'), findsOneWidget);
    });

    testWidgets('a forgotten password needs only the address', (tester) async {
      final auth = FakeAuth();
      await tester.open(sampleTmdb(), auth: auth);
      await tester.click(button('Masuk'));
      await tester.click(button('Lupa password?'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'budi@example.com',
      );
      await tester.click(button('Kirim tautan'));
      expect(auth.resets, ['budi@example.com']);
    });
  });

  // Flutter reports anything that does not fit, which fails the test.
  group('fits', () {
    for (final size in [phone, tablet, const Size(1080, 700), desktop]) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('${size.width} px wide, text at $scale', (tester) async {
          Future<void> open(String path) => tester.open(
            sampleTmdb(),
            size: size,
            path: path,
            auth: FakeAuth(),
            textScale: scale,
          );
          await open('/');
          if (size == phone) {
            await tester.click(button('Filter'));
            expect(menu('Negara'), findsOneWidget);
            await tester.click(button('Acak film').last);
            expect(menu('Negara'), findsNothing);
          }
          await tester.click(button('Masuk'));
          expect(find.byType(Dialog), findsOneWidget);

          for (final path in ['/film/20', '/populer', '/cari?q=nolan']) {
            await tester.pumpWidget(const SizedBox());
            await open(path);
            expect(find.byType(Text), findsWidgets);
          }
        });
      }
    }
  });
}
