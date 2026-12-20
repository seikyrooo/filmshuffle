import 'package:filmshuffle/data/tmdb_service.dart';
import 'package:filmshuffle/models/movie.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_tmdb.dart';

void main() {
  group('a list', () {
    test('survives titles without a date, poster or rating', () async {
      final tmdb = FakeTmdb({
        'trending/movie/week': (_) => listOf([
          film(
            1,
            'Mystery',
            more: {
              'release_date': '',
              'poster_path': null,
              'vote_average': null,
              'vote_count': null,
              'overview': null,
            },
          ),
        ]),
      });
      final movie = (await tmdb.service.popular()).movies.single;
      expect(movie.released, isNull);
      expect(movie.posterUrl(300), isNull);
      expect(movie.votes, 0);
      expect(movie.overview, '');
    });

    test('keeps the Indonesian title of an Indonesian film', () async {
      final tmdb = FakeTmdb({
        'trending/movie/week': (_) => listOf([
          film(
            1,
            "Satan's Slaves",
            more: {
              'original_title': 'Pengabdi Setan',
              'original_language': 'id',
            },
          ),
          film(
            2,
            'Spirited Away',
            more: {'original_title': '千と千尋の神隠し', 'original_language': 'ja'},
          ),
        ]),
      });
      expect((await tmdb.service.popular()).movies.map((m) => m.title), [
        'Pengabdi Setan',
        'Spirited Away',
      ]);
    });

    test('never promises more pages than TMDB hands out', () async {
      final tmdb = FakeTmdb({
        'trending/movie/week': (_) =>
            listOf([film(1, 'A')])..['total_pages'] = 1001,
      });
      expect((await tmdb.service.popular()).totalPages, 500);
    });
  });

  group('details', () {
    Future<MovieDetails> details(Map<String, dynamic> more) =>
        FakeTmdb({'movie/1': (_) => film(1, 'Parasite', more: more)}).service
            .details((type: MediaType.movie, id: 1));

    Map<String, dynamic> translation(String language, String overview) => {
      'iso_639_1': language,
      'data': {'overview': overview},
    };

    test('prefer the Indonesian synopsis, and fall back to English', () async {
      final both = await details({
        'translations': {
          'translations': [
            translation('ms', 'Melayu.'),
            translation('id', 'Indonesia.'),
          ],
        },
      });
      expect(both.movie.overview, 'Indonesia.');

      final english = await details({
        'translations': {
          'translations': [translation('id', '')],
        },
      });
      expect(english.movie.overview, 'About Parasite.');
    });

    test('pick an official trailer people here can follow', () async {
      Map<String, dynamic> video(
        String key,
        String type,
        String language, {
        bool official = true,
        String site = 'YouTube',
      }) => {
        'key': key,
        'type': type,
        'iso_639_1': language,
        'official': official,
        'site': site,
      };

      final many = await details({
        'videos': {
          'results': [
            video('vimeo', 'Trailer', 'en', site: 'Vimeo'),
            video('teaser', 'Teaser', 'en'),
            video('korean', 'Trailer', 'ko'),
            video('copy', 'Trailer', 'en', official: false),
            video('best', 'Trailer', 'en'),
            video('clip', 'Clip', 'id'),
          ],
        },
      });
      expect(many.trailer, 'best');

      final foreign = await details({
        'videos': {
          'results': [video('korean', 'Trailer', 'ko')],
        },
      });
      expect(foreign.trailer, 'korean');

      expect((await details({})).trailer, isNull);
    });

    test('name the services in Indonesia only, each of them once', () async {
      Map<String, dynamic> service(String name) => {'provider_name': name};
      final found = await details({
        'watch/providers': {
          'results': {
            'US': {
              'flatrate': [service('Hulu')],
            },
            'ID': {
              'flatrate': [service('Netflix'), service('Vidio')],
              'ads': [service('Vidio')],
              'buy': [service('Apple TV Store')],
            },
          },
        },
      });
      expect(found.streaming, ['Netflix', 'Vidio']);
    });

    test('leave out what TMDB stores as zero', () async {
      expect((await details({'runtime': 0})).minutes, isNull);
      expect((await details({'runtime': 133})).minutes, 133);
    });

    test('credit the creators of a series', () async {
      final tmdb = FakeTmdb({
        'tv/1': (_) => {
          'id': 1,
          'name': 'Dark',
          'first_air_date': '2017-12-01',
          'number_of_seasons': 3,
          'genres': [
            {'id': 10765, 'name': 'Sci-Fi & Fantasy'},
            {'id': 99999, 'name': 'Something new'},
          ],
          'created_by': [
            {'name': 'Baran bo Odar'},
            {'name': 'Jantje Friese'},
          ],
        },
      });
      final series = await tmdb.service.details((type: MediaType.tv, id: 1));
      expect(series.movie.title, 'Dark');
      expect(series.seasons, 3);
      expect(series.makers, ['Baran bo Odar', 'Jantje Friese']);
      expect(series.genres, ['Fiksi ilmiah & fantasi', 'Something new']);
    });
  });

  test(
    'a person in the results brings along what they are known for',
    () async {
      Map<String, dynamic> person(int id, List<Map<String, dynamic>> known) => {
        'media_type': 'person',
        'id': id,
        'name': 'Christopher Nolan',
        'known_for': known,
      };
      final tmdb = FakeTmdb({
        'search/multi': (_) => listOf([
          person(525, [
            film(27205, 'Inception', more: {'media_type': 'movie'}),
          ]),
          person(9, []),
          {
            'media_type': 'tv',
            'id': 3,
            'name': 'The Nolan Show',
            'first_air_date': '2001-01-01',
          },
        ]),
      });
      final result = await tmdb.service.search('nolan');
      expect(result.titles.movies.map((m) => (m.type, m.title)), [
        (MediaType.movie, 'Inception'),
        (MediaType.tv, 'The Nolan Show'),
      ]);
      expect(result.people, [(id: 525, name: 'Christopher Nolan')]);
    },
  );

  test('a refused or lost request is reported as such', () async {
    final refused = FakeTmdb({'trending/movie/week': (_) => 401});
    await expectLater(
      refused.service.popular(),
      throwsA(isA<TmdbException>().having((e) => e.status, 'status', 401)),
    );
    final lost = TmdbService(
      MockClient((_) async => throw http.ClientException('offline')),
      Uri.parse('http://localhost/tmdb/'),
    );
    await expectLater(
      lost.popular(),
      throwsA(isA<TmdbException>().having((e) => e.status, 'status', isNull)),
    );
  });
}
