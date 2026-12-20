import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../providers/movie_providers.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'movie_facts.dart';
import 'page_frame.dart';
import 'poster.dart';
import 'problem.dart';
import 'trailer.dart';

/// All details of one title. A dialog on large screens, a full page on phones.
class MovieDetailModal extends ConsumerWidget {
  const MovieDetailModal({super.key, required this.movieKey, this.preview});

  final MovieKey movieKey;

  /// What the list already knew, to show while the rest loads.
  final Movie? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phone = MediaQuery.widthOf(context) < phoneLayout;
    final loaded = ref.watch(detailsProvider(movieKey));
    final movie = loaded.value?.movie ?? preview;

    final content = SingleChildScrollView(
      padding: EdgeInsets.all(phone ? 20 : 32),
      child: switch (movie) {
        null when loaded.hasError => _problem(ref, loaded.error!),
        null => const SizedBox(
          height: 360,
          child: Center(child: CircularProgressIndicator()),
        ),
        _ when phone => _phone(ref, movie, loaded),
        _ => _wide(ref, movie, loaded),
      },
    );
    final close = IconButton(
      onPressed: () => Navigator.maybePop(context),
      icon: const Icon(Icons.close),
      tooltip: 'Tutup',
    );

    if (phone) {
      return Scaffold(
        backgroundColor: Palette.panel,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              close,
              Expanded(child: content),
            ],
          ),
        ),
      );
    }
    return Dialog(
      insetPadding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Stack(
          children: [
            content,
            Positioned(top: 12, right: 12, child: close),
          ],
        ),
      ),
    );
  }

  Widget _problem(WidgetRef ref, Object error) =>
      Problem(error, onRetry: () => ref.invalidate(detailsProvider(movieKey)));

  Widget _wide(WidgetRef ref, Movie movie, AsyncValue<MovieDetails> loaded) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          _poster(movie, 300),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [
                // Leaves room for the close button.
                Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: _heading(movie, loaded.value, 40),
                ),
                ..._body(ref, movie, loaded),
              ],
            ),
          ),
        ],
      );

  Widget _phone(WidgetRef ref, Movie movie, AsyncValue<MovieDetails> loaded) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              _poster(movie, 120),
              Expanded(child: _heading(movie, loaded.value, 28)),
            ],
          ),
          ..._body(ref, movie, loaded),
        ],
      );

  Widget _poster(Movie movie, double width) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      width: width,
      height: width * 1.5,
      child: Poster(movie, width: width),
    ),
  );

  Widget _heading(Movie movie, MovieDetails? details, double size) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Semantics(header: true, child: Text(movie.title, style: display(size))),
      MovieFacts(movie, details: details),
    ],
  );

  List<Widget> _body(
    WidgetRef ref,
    Movie movie,
    AsyncValue<MovieDetails> loaded,
  ) {
    final details = loaded.value;
    if (details == null) {
      return [
        if (loaded.hasError)
          _problem(ref, loaded.error!)
        else
          const SizedBox(height: 200),
      ];
    }
    return [
      Text(
        details.movie.overview.isEmpty
            ? 'Belum ada sinopsis.'
            : details.movie.overview,
      ),
      if (details.makers.isNotEmpty || details.cast.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (details.makers.isNotEmpty)
              _Credit(
                movie.type == MediaType.movie ? 'Sutradara' : 'Pembuat',
                details.makers,
              ),
            if (details.cast.isNotEmpty) _Credit('Pemain', details.cast),
          ],
        ),
      StreamingLine(details.streaming),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          if (details.trailer case final trailer?) TrailerButton(trailer),
          FavoriteButton.labelled(details.movie),
        ],
      ),
    ];
  }
}

class _Credit extends StatelessWidget {
  const _Credit(this.role, this.names);

  final String role;
  final List<String> names;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$role ',
          style: const TextStyle(color: Palette.muted),
        ),
        TextSpan(text: names.join(', ')),
      ],
    ),
  );
}
