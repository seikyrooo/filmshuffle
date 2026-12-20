import 'dart:convert';

import 'package:filmshuffle/data/tmdb_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// An item as TMDB puts it in a list of films.
Map<String, dynamic> film(int id, String title, {Map<String, dynamic>? more}) =>
    {
      'id': id,
      'title': title,
      'original_title': title,
      'original_language': 'en',
      'overview': 'About $title.',
      'poster_path': '/$id.jpg',
      'release_date': '2019-05-30',
      'vote_average': 8.46,
      'vote_count': 18000,
      ...?more,
    };

Map<String, dynamic> listOf(List<Map<String, dynamic>> items, {int? total}) => {
  'page': 1,
  'results': items,
  'total_pages': ((total ?? items.length) / 20).ceil(),
  'total_results': total ?? items.length,
};

/// Answers from [answers], by path. A number instead of data becomes that HTTP status.
class FakeTmdb {
  FakeTmdb(this.answers);

  final Map<String, Object Function(Map<String, String> query)> answers;
  final requests = <Uri>[];

  late final service = TmdbService(
    MockClient((request) async {
      requests.add(request.url);
      final path = request.url.path.replaceFirst('/tmdb/', '');
      final answer = answers[path]?.call(request.url.queryParameters) ?? 404;
      return answer is int
          ? http.Response('', answer)
          : http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
    }),
    Uri.parse('http://localhost/tmdb/'),
  );

  /// The queries that were sent to [path].
  List<Map<String, String>> queriesTo(String path) => [
    for (final uri in requests)
      if (uri.path == '/tmdb/$path') uri.queryParameters,
  ];
}
