import 'dart:math';

import 'package:filmshuffle/data/shuffler.dart';
import 'package:filmshuffle/models/film_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_tmdb.dart';

void main() {
  const filter = FilmFilter();

  /// A catalogue of [total] films in pages of 20.
  FakeTmdb catalogue(int total) => FakeTmdb({
    'discover/movie': (query) {
      final first = (int.parse(query['page']!) - 1) * 20;
      return listOf([
        for (var i = first; i < min(first + 20, total); i++) film(i, 'Film $i'),
      ], total: total);
    },
  });

  test('reaches every page, not only the first', () async {
    final tmdb = catalogue(200);
    final shuffler = Shuffler(tmdb.service, Random(1));
    final ids = {
      for (var i = 0; i < 60; i++) (await shuffler.next(filter))!.pick.id,
    };
    expect(ids.any((id) => id < 20), isTrue);
    expect(ids.any((id) => id >= 180), isTrue);
  });

  test('does not repeat a title while there are others', () async {
    final shuffler = Shuffler(catalogue(40).service, Random(2));
    final ids = [
      for (var i = 0; i < 30; i++) (await shuffler.next(filter))!.pick.id,
    ];
    expect(ids.toSet(), hasLength(30));
  });

  test('goes on after everything was shown, without the same one twice in a '
      'row', () async {
    final shuffler = Shuffler(catalogue(3).service, Random(3));
    int? last;
    for (var i = 0; i < 20; i++) {
      final id = (await shuffler.next(filter))!.pick.id;
      expect(id, isNot(last));
      last = id;
    }
  });

  test('uses the first page when the others turn out to be empty', () async {
    final tmdb = FakeTmdb({
      'discover/movie': (query) => query['page'] == '1'
          ? listOf([film(1, 'A')], total: 10000)
          : listOf([], total: 10000),
    });
    final shuffle = await Shuffler(tmdb.service, Random(4)).next(filter);
    expect(shuffle!.pick.id, 1);
  });

  test('keeps the only match there is', () async {
    final shuffler = Shuffler(catalogue(1).service);
    for (var i = 0; i < 3; i++) {
      expect((await shuffler.next(filter))!.pick.id, 0);
    }
  });

  test('lowers the bar for a narrow filter', () async {
    final tmdb = FakeTmdb({
      'discover/movie': (query) => switch (query['vote_count.gte']) {
        '200' => listOf([]),
        '20' => listOf([film(1, 'A')]),
        _ => listOf([film(1, 'A'), film(2, 'B')]),
      },
    });
    final shuffle = await Shuffler(tmdb.service).next(filter);
    expect(shuffle!.others, hasLength(1));
    expect(
      tmdb.queriesTo('discover/movie').map((query) => query['vote_count.gte']),
      ['200', '20', null],
    );
  });

  test('returns nothing when nothing matches', () async {
    final tmdb = FakeTmdb({'discover/movie': (_) => listOf([])});
    expect(await Shuffler(tmdb.service).next(filter), isNull);
  });
}
