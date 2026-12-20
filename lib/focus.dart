import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Marks what the keyboard is on.
const focusSide = BorderSide(color: Palette.text, width: 2);

/// A click moves the focus as well. This marks it only when a key did, like :focus-visible in CSS.
void markFocusForKeyboardOnly() {
  final focus = FocusManager.instance;
  var lastKey = DateTime(0);
  HardwareKeyboard.instance.addHandler((_) {
    lastKey = DateTime.now();
    return false;
  });
  focus.addListener(() {
    final sinceKey = DateTime.now().difference(lastKey);
    focus.highlightStrategy = sinceKey < const Duration(milliseconds: 300)
        ? FocusHighlightStrategy.alwaysTraditional
        : FocusHighlightStrategy.alwaysTouch;
  });
}

bool get focusIsMarked =>
    FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

/// Outlines [child] while the keyboard is on it. Buttons and chips have this in the theme.
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.child});

  final Widget child;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  var _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: _focused && focusIsMarked
            ? const Border.fromBorderSide(focusSide)
            : null,
      ),
      child: widget.child,
    ),
  );
}
