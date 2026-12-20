import 'package:material_ui/material_ui.dart';

import 'models/movie.dart';
import 'pages/home_page.dart';
import 'theme.dart';
import 'widgets/movie_detail_modal.dart';

/// Addresses of the pages. They end up in the address bar, so a film can be shared as a link.
abstract final class Paths {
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
