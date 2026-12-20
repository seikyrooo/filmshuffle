import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'page_frame.dart';

/// The notice that TMDB asks of every app that uses its data.
class PageFooter extends StatelessWidget {
  const PageFooter({super.key});

  @override
  Widget build(BuildContext context) => const PageFrame(
    child: Padding(
      padding: EdgeInsets.only(top: 64, bottom: 32),
      child: Text(
        'Data dan poster film dari TMDB, data layanan streaming dari JustWatch. '
        'Aplikasi ini memakai API TMDB, tetapi tidak didukung atau disertifikasi oleh TMDB.',
        style: TextStyle(fontSize: 14, height: 1.5, color: Palette.muted),
      ),
    ),
  );
}
