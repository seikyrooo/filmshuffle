import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../focus.dart';
import '../format.dart';
import '../models/movie.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'poster.dart';

class MovieCard extends StatelessWidget {
  const MovieCard(this.movie, {super.key, required this.width});

  final Movie movie;
  final double width;

  static const _title = TextStyle(
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w500,
  );
  static const _facts = TextStyle(
    fontSize: 14,
    height: 1.4,
    color: Palette.muted,
  );

  /// Height of a card whose title takes two lines.
  static double heightFor(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    return width * 1.5 +
        8 +
        2 * scaler.scale(_title.fontSize!) * _title.height! +
        scaler.scale(_facts.fontSize!) * _facts.height! +
        4;
  }

  @override
  Widget build(BuildContext context) {
    final facts = [
      if (movie.released case final date?) '${date.year}',
      if (movie.votes > 0) '★ ${rating(movie.rating)}',
    ].join(' · ');
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: width,
              height: width * 1.5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Poster(movie, width: width),
                  Material(
                    type: MaterialType.transparency,
                    child: Semantics(
                      button: true,
                      label: [movie.title, facts].join(', '),
                      child: FocusRing(
                        child: InkWell(
                          hoverColor: Colors.black26,
                          focusColor: Colors.transparent,
                          onTap: () => openMovie(context, movie),
                        ),
                      ),
                    ),
                  ),
                  Positioned(top: 4, right: 4, child: FavoriteButton(movie)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _title,
                ),
                Text(facts, maxLines: 1, style: _facts),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
