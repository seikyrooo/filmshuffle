import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/movie.dart';
import '../providers/movie_providers.dart';
import '../theme.dart';
import '../widgets/movie_grid.dart';
import '../widgets/navbar.dart';
import '../widgets/page_frame.dart';
import 'movie_list_page.dart';

/// Titles that match a search, with the people of that name above them.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, required this.query});

  final String query;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  var _people = <Person>[];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          NavBar(query: widget.query),
          if (widget.query.isNotEmpty)
            Expanded(
              child: MovieGrid(
                header: _header(context),
                load: (page) async {
                  final result = await ref
                      .read(tmdbProvider)
                      .search(widget.query, page: page);
                  if (page == 1 && mounted) {
                    setState(() => _people = result.people);
                  }
                  return result.titles;
                },
                emptyText: 'Tidak ada judul yang cocok.',
              ),
            ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageTitle(
        'Hasil untuk “${widget.query}”',
        // On a phone there is one next to the search field already.
        back: MediaQuery.widthOf(context) >= phoneLayout,
      ),
      if (_people.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final person in _people.take(6))
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, Paths.person(person)),
                  icon: const Icon(Icons.person_outline, color: Palette.muted),
                  label: Text(person.name),
                ),
            ],
          ),
        ),
    ],
  );
}
