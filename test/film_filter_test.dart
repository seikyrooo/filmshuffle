import 'package:filmshuffle/models/film_filter.dart';
import 'package:filmshuffle/models/movie.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 20);

  test('every kind asks TMDB for something else', () {
    final queries = {
      for (final kind in ContentKind.values)
        '${kind.media} ${FilmFilter(kind: kind).toQuery(today)}',
    };
    expect(queries, hasLength(ContentKind.values.length));
  });

  test('titles that are not out yet are left out', () {
    expect(
      const FilmFilter().toQuery(today)['primary_release_date.lte'],
      '2026-12-20',
    );
    expect(
      const FilmFilter(kind: ContentKind.series)
          .toQuery(today)['first_air_date.lte'],
      '2026-12-20',
    );
  });

  test('a genre is added to the one of the kind', () {
    const filter = FilmFilter(kind: ContentKind.anime, genre: Genre.horror);
    expect(filter.toQuery(today)['with_genres'], '16,27');
  });

  test('country means where a title was made, not where it was released', () {
    const filter = FilmFilter(country: Country.southKorea);
    expect(filter.toQuery(today)['with_origin_country'], 'KR');
    expect(filter.toQuery(today), isNot(contains('region')));
  });

  test('films and series name the year differently', () {
    const film = FilmFilter(year: 1999);
    const series = FilmFilter(kind: ContentKind.series, year: 1999);
    expect(film.toQuery(today)['primary_release_year'], '1999');
    expect(series.toQuery(today)['first_air_date_year'], '1999');
  });

  test('a genre that series do not have is dropped when switching to them', () {
    const horror = FilmFilter(genre: Genre.horror, year: 2020);
    final series = horror.withKind(ContentKind.series);
    expect(series.genre, isNull);
    expect(series.year, 2020);
    expect(
      const FilmFilter(genre: Genre.comedy).withKind(ContentKind.series).genre,
      Genre.comedy,
    );
  });

  test('a choice can be taken back', () {
    const filter = FilmFilter(country: Country.japan, streaming: true);
    final cleared = filter.copyWith(country: () => null, streaming: false);
    expect(cleared, const FilmFilter());
    expect(cleared.isDefault, isTrue);
    expect(filter.activeCount, 2);
  });

  test('every genre of a kind has an id there', () {
    for (final media in MediaType.values) {
      for (final genre in Genre.listFor(media)) {
        expect(genre.idFor(media), isNotNull, reason: '$genre $media');
      }
    }
  });
}
