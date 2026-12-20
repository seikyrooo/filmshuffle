import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import 'api_constants.dart';

class TMDBService {
  final String _baseUrl = ApiConstants.baseUrl;
  final String _apiKey = ApiConstants.apiKey;

  // Daftar genre ID TMDB
  static const Map<String, int> genreMap = {
    "Action": 28,
    "Adventure": 12,
    "Animation": 16,
    "Comedy": 35,
    "Crime": 80,
    "Drama": 18,
    "Fantasy": 14,
    "Horror": 27,
    "Romance": 10749,
    "Sci-Fi": 878,
    "Thriller": 53,
  };

  // Daftar kode negara (region) TMDB
  static const Map<String, String> countryMap = {
    "USA": "US",
    "UK": "GB",
    "Japan": "JP",
    "Korea": "KR",
    "China": "CN",
    "France": "FR",
    "Indonesia": "ID",
    "Germany": "DE",
  };

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    final url = Uri.parse(
        '$_baseUrl/movie/popular?api_key=$_apiKey&language=id-ID&page=$page');
    return await _fetchMovies(url);
  }

  // Fungsi discover + search dengan filter
  Future<List<Movie>> discoverMovies({
    String query = '',
    int? genreId,
    int? year,
    String? region,
    int page = 1,
  }) async {
    final uri = Uri.parse('$_baseUrl/${query.isEmpty ? 'discover/movie' : 'search/movie'}')
        .replace(queryParameters: {
      'api_key': _apiKey,
      'language': 'id-ID', // Sinopsis tetap Indonesia
      'page': page.toString(),
      if (query.isNotEmpty) 'query': query,
      if (genreId != null) 'with_genres': genreId.toString(),
      if (year != null) 'year': year.toString(),
      if (region != null) 'region': region,
    });

    return await _fetchMovies(uri);
  }

  Future<Movie> getMovieDetails(int movieId) async {
    final url = Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&language=id-ID');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return Movie.fromJson(json.decode(response.body));
    } else {
      throw Exception("Gagal mengambil detail film");
    }
  }

  /// Ambil YouTube key trailer
  /// Parameter [language] default 'en-US' untuk suara asli (original audio)
  Future<String?> getTrailerKey(int movieId, {String language = 'en-US'}) async {
    final url = Uri.parse('$_baseUrl/movie/$movieId/videos?api_key=$_apiKey&language=$language');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final results = json.decode(response.body)['results'] as List;
      final trailer = results.firstWhere(
        (video) => video['site'] == 'YouTube' && video['type'] == 'Trailer',
        orElse: () => null,
      );
      return trailer?['key'];
    }
    return null;
  }

  Future<List<Movie>> _fetchMovies(Uri url) async {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List)
          .map((json) => Movie.fromJson(json))
          .toList();
    } else {
      throw Exception("Gagal mengambil data film");
    }
  }
}