import 'package:material_ui/material_ui.dart';

import '../data/shuffler.dart';
import '../models/movie.dart';
import '../theme.dart';
import 'poster.dart';

/// A strip of film that runs past and stops at the picked title.
class FilmStrip extends StatefulWidget {
  const FilmStrip({
    super.key,
    required this.shuffle,
    required this.onStop,
    required this.posterWidth,
  });

  /// Every new object makes the strip run once, also when the same title was picked again.
  final Shuffle? shuffle;
  final VoidCallback onStop;
  final double posterWidth;

  /// Room for the sprocket holes on either side of the posters.
  static const edge = 28.0;

  @override
  State<FilmStrip> createState() => _FilmStripState();
}

class _FilmStripState extends State<FilmStrip>
    with SingleTickerProviderStateMixin {
  static const _gap = 12.0;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  /// The strip rests on the second to last frame, with a bit of its neighbours in view.
  var _frames = <Movie?>[null, null, null];

  @override
  void initState() {
    super.initState();
    if (widget.shuffle != null) _run(widget.shuffle!);
  }

  @override
  void didUpdateWidget(FilmStrip old) {
    super.didUpdateWidget(old);
    final shuffle = widget.shuffle;
    if (shuffle != null && shuffle != old.shuffle) _run(shuffle);
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run(Shuffle shuffle) async {
    // didUpdateWidget may not look up the pixel ratio yet.
    await Future<void>.value();
    if (!mounted) return;
    await _loadPoster(shuffle.pick).timeout(
      const Duration(seconds: 3),
      // A slow poster can still appear after the strip has stopped.
      onTimeout: () {},
    );
    if (!mounted || shuffle != widget.shuffle) return;

    setState(() {
      _frames = [
        ..._frames.sublist(_frames.length - 3),
        ...shuffle.others.skip(1),
        shuffle.pick,
        shuffle.others.firstOrNull,
      ];
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      await _controller.forward(from: 0);
    }
    if (mounted && shuffle == widget.shuffle) widget.onStop();
  }

  Future<void> _loadPoster(Movie movie) async {
    final image = Poster.image(context, movie, widget.posterWidth);
    if (image == null) return;
    await precacheImage(image, context, onError: (_, _) {});
  }

  @override
  Widget build(BuildContext context) {
    final posterHeight = widget.posterWidth * 1.5;
    final step = posterHeight + _gap;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: widget.posterWidth + 2 * FilmStrip.edge,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final top = (constraints.maxHeight - posterHeight) / 2;
            return AnimatedBuilder(
              animation: _progress,
              builder: (context, _) {
                // From the frame at rest (1) to the new one, both with a neighbour on each side.
                final position = 1 + _progress.value * (_frames.length - 3);
                return CustomPaint(
                  painter: _SprocketHoles(offset: -position * step),
                  child: Stack(
                    children: [
                      for (final (i, movie) in _frames.indexed)
                        if ((i - position).abs() < 2)
                          Positioned(
                            top: top + (i - position) * step,
                            left: FilmStrip.edge,
                            width: widget.posterWidth,
                            height: posterHeight,
                            child: movie == null
                                ? const ColoredBox(color: Palette.panel)
                                : Poster(movie, width: widget.posterWidth),
                          ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SprocketHoles extends CustomPainter {
  const _SprocketHoles({required this.offset});

  final double offset;

  static const _size = Size(12, 16);
  static const _spacing = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Palette.ink);
    final hole = Paint()..color = Palette.line;
    const inset = (FilmStrip.edge - 12) / 2;
    for (var y = offset % _spacing - _spacing; y < size.height; y += _spacing) {
      for (final x in [inset, size.width - inset - _size.width]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Offset(x, y) & _size,
            const Radius.circular(3),
          ),
          hole,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SprocketHoles old) => old.offset != offset;
}
