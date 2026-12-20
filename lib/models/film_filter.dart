import 'movie.dart';

/// What to look for. Each kind knows how TMDB describes it.
enum ContentKind {
  // 16 is animation, 99 documentary.
  liveAction('Live action', MediaType.movie, {'without_genres': '16,99'}),
  anime('Anime', MediaType.movie, {
    'with_genres': '16',
    'with_original_language': 'ja',
  }),
  westernCartoon('Kartun Barat', MediaType.movie, {
    'with_genres': '16',
    'with_original_language': 'en|fr|de|es|it|nl|da|sv|no',
  }),
  // Types 2 and 4 are scripted series, 3 and 5 reality and talk shows.
  series('Serial TV', MediaType.tv, {'with_type': '2|4'}),
  documentary('Dokumenter', MediaType.movie, {'with_genres': '99'}),
  // Films of unknown length are stored as 0 minutes. A third of the others turn out to be
  // feature films, so the keywords "short film" and "animated short" have to confirm it.
  short('Film pendek', MediaType.movie, {
    'with_runtime.gte': '1',
    'with_runtime.lte': '40',
    'with_keywords': '263548|371323',
  }),
  variety('Variety show', MediaType.tv, {'with_type': '3|5'});

  const ContentKind(this.label, this.media, this.query);

  final String label;
  final MediaType media;
  final Map<String, String> query;
}

/// Series have fewer genres than films, and some are merged into one.
enum Genre {
  action(28, 'Aksi', 10759, 'Aksi & petualangan'),
  adventure(12, 'Petualangan'),
  comedy(35, 'Komedi', 35),
  crime(80, 'Kriminal', 80),
  drama(18, 'Drama', 18),
  family(10751, 'Keluarga', 10751),
  fantasy(14, 'Fantasi'),
  horror(27, 'Horor'),
  mystery(9648, 'Misteri', 9648),
  romance(10749, 'Romantis'),
  sciFi(878, 'Fiksi ilmiah', 10765, 'Fiksi ilmiah & fantasi'),
  thriller(53, 'Thriller');

  const Genre(this._movieId, this._label, [this._tvId, this._tvLabel]);

  final int _movieId;
  final String _label;
  final int? _tvId;
  final String? _tvLabel;

  int? idFor(MediaType media) => media == MediaType.tv ? _tvId : _movieId;

  String labelFor(MediaType media) =>
      media == MediaType.tv ? _tvLabel ?? _label : _label;

  static List<Genre> listFor(MediaType media) => [
    for (final genre in values)
      if (genre.idFor(media) != null) genre,
  ];
}

enum Country {
  indonesia('ID', 'Indonesia'),
  unitedStates('US', 'Amerika Serikat'),
  southKorea('KR', 'Korea Selatan'),
  japan('JP', 'Jepang'),
  china('CN', 'Tiongkok'),
  hongKong('HK', 'Hong Kong'),
  thailand('TH', 'Thailand'),
  india('IN', 'India'),
  unitedKingdom('GB', 'Inggris'),
  france('FR', 'Prancis'),
  germany('DE', 'Jerman'),
  spain('ES', 'Spanyol');

  const Country(this.code, this.label);

  final String code;
  final String label;
}

/// The choices of the visitor. Null means "any".
class FilmFilter {
  const FilmFilter({
    this.kind = ContentKind.liveAction,
    this.genre,
    this.year,
    this.country,
    this.streaming = false,
  });

  final ContentKind kind;
  final Genre? genre;
  final int? year;
  final Country? country;

  /// Only titles on a subscription or free service in Indonesia.
  final bool streaming;

  bool get isDefault => activeCount == 0;

  /// How many choices differ from the start of a visit.
  int get activeCount => [
    kind != ContentKind.liveAction,
    genre != null,
    year != null,
    country != null,
    streaming,
  ].where((changed) => changed).length;

  /// A genre the new kind does not have is dropped, or nothing would ever match.
  FilmFilter withKind(ContentKind kind) => FilmFilter(
    kind: kind,
    genre: genre?.idFor(kind.media) == null ? null : genre,
    year: year,
    country: country,
    streaming: streaming,
  );

  /// Takes functions for the choices that can also go back to null.
  FilmFilter copyWith({
    Genre? Function()? genre,
    int? Function()? year,
    Country? Function()? country,
    bool? streaming,
  }) => FilmFilter(
    kind: kind,
    genre: genre == null ? this.genre : genre(),
    year: year == null ? this.year : year(),
    country: country == null ? this.country : country(),
    streaming: streaming ?? this.streaming,
  );

  /// Parameters for TMDB's discover endpoint, limited to titles that are out on [today].
  Map<String, String> toQuery(DateTime today) {
    final (dateField, yearField) = switch (kind.media) {
      MediaType.movie => ('primary_release_date', 'primary_release_year'),
      MediaType.tv => ('first_air_date', 'first_air_date_year'),
    };
    final genres = [kind.query['with_genres'], genre?.idFor(kind.media)];
    return {
      ...kind.query,
      if (genres.nonNulls.isNotEmpty) 'with_genres': genres.nonNulls.join(','),
      if (year != null) yearField: '$year',
      '$dateField.lte': today.toIso8601String().substring(0, 10),
      if (country != null) 'with_origin_country': country!.code,
      if (streaming) ...{
        'watch_region': 'ID',
        'with_watch_monetization_types': 'flatrate|free|ads',
      },
    };
  }

  @override
  bool operator ==(Object other) =>
      other is FilmFilter &&
      other.kind == kind &&
      other.genre == genre &&
      other.year == year &&
      other.country == country &&
      other.streaming == streaming;

  @override
  int get hashCode => Object.hash(kind, genre, year, country, streaming);
}
