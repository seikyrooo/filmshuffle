import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// From this width on, the filter, the film strip and the details stand side by side.
const wideLayout = 1080.0;

/// Below this width the page is laid out for a phone.
const phoneLayout = 680.0;

/// Keeps content away from the edges, and from growing too wide on large screens.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.child});

  static const _maxWidth = 1280.0;

  static double inset(double width) =>
      max(width < phoneLayout ? 20 : 48, (width - _maxWidth) / 2);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: inset(MediaQuery.widthOf(context)),
    ),
    child: child,
  );
}
