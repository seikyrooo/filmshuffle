import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/movie.dart';
import '../providers/movie_providers.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'movie_facts.dart';
import 'trailer.dart';

/// What there is to know about the picked title, next to the film strip.
class SingleRecommendation extends ConsumerWidget {
  const SingleRecommendation(this.movie, {super.key});

  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(detailsProvider(movie.key));
    final details = loaded.value;
    // The list only knows the English text, so that one is for when the details do not come.
    final overview = details?.movie.overview ?? movie.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          header: true,
          child: Text(
            movie.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: display(movie.title.length > 28 ? 34 : 44),
          ),
        ),
        const SizedBox(height: 12),
        MovieFacts(movie, details: details),
        if (details != null) StreamingLine(details.streaming),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (details?.trailer case final trailer?) TrailerButton(trailer),
            FavoriteButton.labelled(movie),
            OutlinedButton(
              onPressed: () => openMovie(context, movie),
              child: const Text('Detail'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (loaded.isLoading)
          const SizedBox(height: 96)
        else
          Text(
            overview.isEmpty ? 'Belum ada sinopsis.' : overview,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
