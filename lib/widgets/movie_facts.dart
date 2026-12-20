import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../models/movie.dart';
import '../theme.dart';

/// Year, length, genres and rating. Grows as soon as the details are there.
class MovieFacts extends StatelessWidget {
  const MovieFacts(this.movie, {super.key, this.details});

  final Movie movie;
  final MovieDetails? details;

  @override
  Widget build(BuildContext context) {
    final facts = [
      if (movie.released case final date?) '${date.year}',
      if (details?.minutes case final minutes?) duration(minutes),
      if (details?.seasons case final seasons?) '$seasons musim',
      if (details case MovieDetails(:final genres) when genres.isNotEmpty)
        genres.join(', '),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (facts.isNotEmpty)
          Text(facts.join(' · '), style: const TextStyle(color: Palette.muted)),
        if (movie.votes > 0)
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Palette.star, size: 20),
              const SizedBox(width: 4),
              Text(
                rating(movie.rating),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Flexible(
                child: Text(
                  ' dari ${thousands(movie.votes)} penilaian',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Palette.muted),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class StreamingLine extends StatelessWidget {
  const StreamingLine(this.services, {super.key});

  final List<String> services;

  @override
  Widget build(BuildContext context) => services.isEmpty
      ? const Text(
          'Belum ada di layanan streaming Indonesia.',
          style: TextStyle(color: Palette.muted),
        )
      : Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'Nonton di ',
                style: TextStyle(color: Palette.muted),
              ),
              TextSpan(
                text: services.join(', '),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
}
