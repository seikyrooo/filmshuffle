import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../theme.dart';
import '../widgets/movie_grid.dart';
import '../widgets/navbar.dart';

/// A list that keeps growing while scrolling.
class MovieListPage extends ConsumerWidget {
  const MovieListPage({super.key, required this.title, required this.load});

  final String title;
  final Future<MoviePage> Function(WidgetRef ref, int page) load;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const NavBar(),
          Expanded(
            child: MovieGrid(
              header: PageTitle(title),
              load: (page) => load(ref, page),
              emptyText: 'Tidak ada film di sini.',
            ),
          ),
        ],
      ),
    ),
  );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.back = true});

  final String text;
  final bool back;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 24),
    child: Row(
      spacing: 8,
      children: [
        if (back) const BackButton(),
        Expanded(
          child: Semantics(header: true, child: Text(text, style: display(36))),
        ),
      ],
    ),
  );
}
