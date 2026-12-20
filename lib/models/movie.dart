/// TMDB keeps films and series apart. Their ids overlap, so an id alone is not enough.
enum MediaType { movie, tv }

typedef MovieKey = ({MediaType type, int id});

/// A film or a series, as it appears in a list.
class Movie {
  const Movie({
    required this.type,
    required this.id,
    required this.title,
    this.overview = '',
    this.posterPath,
    this.rating = 0,
    this.votes = 0,
    this.released,
  });

  /// Reads an item of a TMDB list. [type] is needed where the item does not name its own.
  factory Movie.fromJson(Map<String, dynamic> json, {MediaType? type}) {
    type ??= json['media_type'] == 'tv' ? MediaType.tv : MediaType.movie;
    final (title, original, date) = switch (type) {
      MediaType.movie => ('title', 'original_title', 'release_date'),
      MediaType.tv => ('name', 'original_name', 'first_air_date'),
    };
    return Movie(
      type: type,
      id: json['id'] as int,
      // Lists are asked for in English, which would turn "Pengabdi Setan" into "Satan's Slaves".
      title:
          json[json['original_language'] == 'id' ? original : title]
              as String? ??
          'Tanpa judul',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
      votes: (json['vote_count'] as num?)?.toInt() ?? 0,
      released: DateTime.tryParse(json[date] as String? ?? ''),
    );
  }

  final MediaType type;
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double rating;
  final int votes;

  /// Null for titles that TMDB has no date for.
  final DateTime? released;

  MovieKey get key => (type: type, id: id);

  static const _posterWidths = [154, 185, 342, 500, 780];

  /// The smallest poster that still covers [width] physical pixels.
  String? posterUrl(double width) {
    if (posterPath == null) return null;
    final size = _posterWidths.firstWhere((w) => w >= width, orElse: () => 780);
    return 'https://image.tmdb.org/t/p/w$size$posterPath';
  }
}

/// One page of a TMDB list.
typedef MoviePage = ({List<Movie> movies, int totalPages, int totalResults});

/// Everything the detail view shows.
class MovieDetails {
  const MovieDetails({
    required this.movie,
    this.minutes,
    this.seasons,
    this.genres = const [],
    this.makers = const [],
    this.cast = const [],
    this.trailer,
    this.streaming = const [],
  });

  final Movie movie;
  final int? minutes;
  final int? seasons;
  final List<String> genres;

  /// The directors of a film, or the creators of a series.
  final List<String> makers;
  final List<String> cast;

  /// YouTube video id.
  final String? trailer;

  /// Subscription and free services that carry the title in Indonesia.
  final List<String> streaming;
}

/// An actor, director or other crew member that matched a search.
typedef Person = ({int id, String name});
