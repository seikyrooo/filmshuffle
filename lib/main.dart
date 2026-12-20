import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'focus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter paints on a canvas. This adds the elements that screen readers need.
  SemanticsBinding.instance.ensureSemantics();
  usePathUrlStrategy();
  markFocusForKeyboardOnly();

  runApp(
    ProviderScope(
      // Failed requests are repeated by the visitor, with a button.
      retry: (_, _) => null,
      child: const FilmShuffleApp(),
    ),
  );
}
