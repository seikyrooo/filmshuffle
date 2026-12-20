import 'package:material_ui/material_ui.dart';

import 'models/movie.dart';
import 'pages/home_page.dart';
import 'pages/movie_list_page.dart';
import 'pages/search_page.dart';
import 'providers/movie_providers.dart';
import 'theme.dart';
import 'widgets/movie_detail_modal.dart';

/// Addresses of the pages. They end up in the address bar, so a film can be shared as a link.
abstract final class Paths {
  static const popular = '/populer';
  static const matches = '/pilihan';
  static const favorites = '/favorit';

  static String search(String query) =>
      '${Uri(path: '/cari', queryParameters: {'q': query})}';

  static String person(Person person) =>
      '${Uri(path: '/orang/${person.id}', queryParameters: {'nama': person.name})}';

  static String movie(MovieKey key) => switch (key.type) {
    MediaType.movie => '/film/${key.id}',
    MediaType.tv => '/serial/${key.id}',
  };
}

class FilmShuffleApp extends StatelessWidget {
  const FilmShuffleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FilmShuffle',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('id'),
    supportedLocales: const [Locale('id')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    onGenerateRoute: _route,
    onUnknownRoute: (_) =>
        _page(const RouteSettings(name: '/'), const HomePage()),
  );

  static Route<void>? _route(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '/');
    final id = int.tryParse(uri.pathSegments.elementAtOrNull(1) ?? '');
    return switch (uri.pathSegments) {
      [] => _page(settings, const HomePage()),
      ['populer'] => _page(
        settings,
        MovieListPage(
          title: 'Populer minggu ini',
          load: (ref, page) => ref.read(tmdbProvider).popular(page: page),
        ),
      ),
      ['pilihan'] => _page(
        settings,
        MovieListPage(
          title: 'Sesuai pilihanmu',
          load: (ref, page) => ref
              .read(tmdbProvider)
              .discover(ref.read(filterProvider), page: page),
        ),
      ),
      ['favorit'] => _page(settings, const FavoriteListPage()),
      ['cari'] => _page(
        settings,
        SearchPage(query: uri.queryParameters['q'] ?? ''),
      ),
      ['orang', _] when id != null => _page(
        settings,
        MovieListPage(
          title: uri.queryParameters['nama'] ?? 'Film',
          load: (ref, page) => ref.read(tmdbProvider).byPerson(id, page: page),
        ),
      ),
      ['film', _] when id != null => _movie(settings, MediaType.movie, id),
      ['serial', _] when id != null => _movie(settings, MediaType.tv, id),
      _ => null,
    };
  }

  static Route<void> _page(RouteSettings settings, Widget page) =>
      MaterialPageRoute(settings: settings, builder: (_) => page);

  static Route<void> _movie(RouteSettings settings, MediaType type, int id) =>
      RawDialogRoute(
        settings: settings,
        barrierLabel: 'Tutup',
        barrierColor: const Color(0xCC060A14),
        pageBuilder: (_, _, _) => MovieDetailModal(
          movieKey: (type: type, id: id),
          preview: settings.arguments as Movie?,
        ),
        transitionBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}

void openMovie(BuildContext context, Movie movie) =>
    Navigator.pushNamed(context, Paths.movie(movie.key), arguments: movie);
