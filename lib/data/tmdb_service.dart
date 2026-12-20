import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/film_filter.dart';
import '../models/movie.dart';

class TmdbException implements Exception {
  const TmdbException([this.status]);

  /// Null when no answer came back at all.
  final int? status;

  @override
  String toString() => 'TmdbException($status)';
}

/// Talks to TMDB through the proxy in docker/nginx.conf.template, which adds the API key.
class TmdbService {
  TmdbService(this._client, this._base);

  final http.Client _client;
  final Uri _base;

  static const _maxPage = 500;

  /// Films that most people looked at this week.
  Future<MoviePage> popular({int page = 1}) =>
      _list('trending/movie/week', MediaType.movie, {}, page);

  Future<MoviePage> discover(
    FilmFilter filter, {
    int page = 1,
    int minVotes = 0,
    double minRating = 0,
  }) => _list('discover/${filter.kind.media.name}', filter.kind.media, {
    ...filter.toQuery(DateTime.now()),
    if (minVotes > 0) 'vote_count.gte': '$minVotes',
    if (minRating > 0) 'vote_average.gte': '$minRating',
  }, page);

  /// Films someone acted in or worked on.
  Future<MoviePage> byPerson(int personId, {int page = 1}) => _list(
    'discover/movie',
    MediaType.movie,
    {'with_people': '$personId'},
    page,
  );

  /// Looks in titles and names at once. A person brings along what they are known for.
  Future<({MoviePage titles, List<Person> people})> search(
    String query, {
    int page = 1,
  }) async {
    final json = await _get('search/multi', {'query': query, 'page': '$page'});
    final results = _maps(json['results']);
    return (
      titles: (
        movies: [
          for (final item in results)
            if (item['media_type'] == 'person')
              for (final known in _maps(item['known_for']))
                Movie.fromJson(known)
            else
              Movie.fromJson(item),
        ],
        totalPages: json['total_pages'] as int,
        totalResults: json['total_results'] as int,
      ),
      // Namesakes without any known title are of no use to someone who looks for a film.
      people: {
        for (final item in results.reversed)
          if (item['media_type'] == 'person' &&
              _maps(item['known_for']).isNotEmpty)
            item['name'] as String: (
              id: item['id'] as int,
              name: item['name'] as String,
            ),
      }.values.toList().reversed.toList(),
    );
  }

  Future<Movie> movie(MovieKey key) async =>
      Movie.fromJson(await _get('${key.type.name}/${key.id}'), type: key.type);

  Future<MovieDetails> details(MovieKey key) async {
    final json = await _get('${key.type.name}/${key.id}', {
      'append_to_response': 'videos,credits,translations,watch/providers',
      'include_video_language':
          'id,en,null,ja,ko,zh,cn,th,hi,ta,te,fr,de,es,it,pt,ru,tr',
    });
    final movie = Movie.fromJson(json, type: key.type);
    return MovieDetails(
      movie: Movie(
        type: movie.type,
        id: movie.id,
        title: movie.title,
        overview: _indonesianOverview(json) ?? movie.overview,
        posterPath: movie.posterPath,
        rating: movie.rating,
        votes: movie.votes,
        released: movie.released,
      ),
      minutes: _positive(json['runtime']),
      seasons: _positive(json['number_of_seasons']),
      genres: [
        for (final genre in _maps(json['genres']))
          _genreName(genre['id'] as int, key.type) ?? genre['name'] as String,
      ],
      makers: switch (key.type) {
        MediaType.movie => [
          for (final member in _maps(json['credits']?['crew']))
            if (member['job'] == 'Director') member['name'] as String,
        ],
        MediaType.tv => [
          for (final creator in _maps(json['created_by']))
            creator['name'] as String,
        ],
      },
      cast: [
        for (final actor in _maps(json['credits']?['cast']).take(5))
          actor['name'] as String,
      ],
      trailer: _trailer(_maps(json['videos']?['results'])),
      streaming: {
        for (final kind in ['flatrate', 'free', 'ads'])
          for (final provider in _maps(
            json['watch/providers']?['results']?['ID']?[kind],
          ))
            provider['provider_name'] as String,
      }.toList(),
    );
  }

  static List<Map<String, dynamic>> _maps(Object? list) =>
      (list as List? ?? const []).cast();

  /// TMDB uses 0 for "unknown".
  static int? _positive(Object? number) =>
      number is int && number > 0 ? number : null;

  static String? _indonesianOverview(Map<String, dynamic> json) {
    for (final item in _maps(json['translations']?['translations'])) {
      final text = item['data']?['overview'] as String? ?? '';
      if (item['iso_639_1'] == 'id' && text.isNotEmpty) return text;
    }
    return null;
  }

  static String? _genreName(int id, MediaType media) {
    for (final genre in Genre.listFor(media)) {
      if (genre.idFor(media) == id) return genre.labelFor(media);
    }
    return const {
      16: 'Animasi',
      36: 'Sejarah',
      37: 'Western',
      99: 'Dokumenter',
      10402: 'Musik',
      10752: 'Perang',
      10762: 'Anak-anak',
      10763: 'Berita',
      10768: 'Perang & politik',
      10770: 'Film TV',
    }[id];
  }

  /// A trailer before a teaser, an official one before a copy, a language people here can follow before others.
  static String? _trailer(List<Map<String, dynamic>> videos) {
    int score(Map<String, dynamic> video) =>
        (video['type'] == 'Trailer' ? 4 : 0) +
        (video['official'] == true ? 2 : 0) +
        (const ['id', 'en'].contains(video['iso_639_1']) ? 1 : 0);

    Map<String, dynamic>? best;
    for (final video in videos) {
      if (video['site'] != 'YouTube') continue;
      if (video['type'] != 'Trailer' && video['type'] != 'Teaser') continue;
      if (best == null || score(video) > score(best)) best = video;
    }
    return best?['key'] as String?;
  }

  Future<MoviePage> _list(
    String path,
    MediaType type,
    Map<String, String> query,
    int page,
  ) async {
    final json = await _get(path, {...query, 'page': '$page'});
    return (
      movies: [
        for (final item in _maps(json['results']))
          Movie.fromJson(item, type: type),
      ],
      // TMDB counts further than it lets you read.
      totalPages: (json['total_pages'] as int).clamp(0, _maxPage),
      totalResults: json['total_results'] as int,
    );
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    final uri = _base
        .resolve(path)
        .replace(queryParameters: {'language': 'en-US', ...query});
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 20));
    } on Exception {
      throw const TmdbException();
    }
    if (response.statusCode != 200) throw TmdbException(response.statusCode);
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
