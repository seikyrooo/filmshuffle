import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'focus.dart';
import 'providers/favorite_provider.dart';
import 'services/favorite_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter paints on a canvas. This adds the elements that screen readers need.
  SemanticsBinding.instance.ensureSemantics();
  usePathUrlStrategy();
  markFocusForKeyboardOnly();

  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      // Failed requests are repeated by the visitor, with a button.
      retry: (_, _) => null,
      overrides: [
        browserFavoritesProvider.overrideWithValue(
          BrowserFavorites(preferences),
        ),
      ],
      child: const FilmShuffleApp(),
    ),
  );
}
