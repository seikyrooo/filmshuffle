import 'package:filmshuffle/app.dart';
import 'package:filmshuffle/focus.dart';
import 'package:filmshuffle/providers/movie_providers.dart';
import 'package:filmshuffle/widgets/film_strip.dart';
import 'package:filmshuffle/widgets/single_recommendation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_tmdb.dart';

const phone = Size(360, 640);
const tablet = Size(768, 1024);
const desktop = Size(1440, 900);

/// Enough of TMDB for every page.
FakeTmdb sampleTmdb() => FakeTmdb({
  'discover/movie': (query) => query['with_genres'] == '27'
      ? listOf([film(50, 'Pengabdi Setan')])
      : query['primary_release_year'] != null
      ? listOf([])
      : listOf([film(20, 'Parasite'), film(21, 'Okja')]),
  'discover/tv': (_) => listOf([
    {'id': 70, 'name': 'Dark', 'first_air_date': '2017-12-01'},
  ]),
  for (final (id, title) in [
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
        overrides: [tmdbProvider.overrideWithValue(tmdb.service)],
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

  testWidgets('the shuffle keeps to the filter', (tester) async {
    await tester.open(sampleTmdb());
    await tester.click(menu('Genre'));
    await tester.click(find.text('Horor').last);
    await tester.click(button('Acak film'));
    expect(picked(tester), 'Pengabdi Setan');

    await tester.click(find.byTooltip('Hapus semua filter'));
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

  testWidgets('a lost connection can be tried again', (tester) async {
    var online = false;
    final good = sampleTmdb();
    final tmdb = FakeTmdb({
      for (final MapEntry(:key, :value) in good.answers.entries)
        key: (query) => online ? value(query) : 500,
    });
    await tester.open(tmdb);
    expect(find.text('Data film gagal diambil.'), findsOneWidget);

    online = true;
    await tester.click(button('Coba lagi'));
    expect(find.byType(SingleRecommendation), findsOneWidget);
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
            textScale: scale,
          );
          await open('/');
          if (size == phone) {
            await tester.click(button('Filter'));
            expect(menu('Negara'), findsOneWidget);
            await tester.click(button('Acak film').last);
            expect(menu('Negara'), findsNothing);
          }
          for (final path in ['/film/20']) {
            await tester.pumpWidget(const SizedBox());
            await open(path);
            expect(find.byType(Text), findsWidgets);
          }
        });
      }
    }
  });
}
