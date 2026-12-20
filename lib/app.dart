import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'theme.dart';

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
    home: const HomePage(),
  );
}
