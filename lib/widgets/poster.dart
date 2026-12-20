import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../theme.dart';

/// A poster, or the title where there is none.
class Poster extends StatelessWidget {
  const Poster(this.movie, {super.key, required this.width});

  final Movie movie;
  final double width;

  static ImageProvider? image(BuildContext context, Movie movie, double width) {
    final url = movie.posterUrl(width * MediaQuery.devicePixelRatioOf(context));
    return url == null ? null : NetworkImage(url);
  }

  @override
  Widget build(BuildContext context) {
    final image = Poster.image(context, movie, width);
    return ExcludeSemantics(
      child: ColoredBox(
        color: Palette.panel,
        child: image == null
            ? _title()
            : Image(
                image: image,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => _title(),
              ),
      ),
    );
  }

  Widget _title() => Center(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        movie.title,
        textAlign: TextAlign.center,
        maxLines: 5,
        overflow: TextOverflow.ellipsis,
        style: display(width / 9).copyWith(color: Palette.muted),
      ),
    ),
  );
}
