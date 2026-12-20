import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// YouTube's own player, in an iframe.
Widget trailerFrame(String youtubeId) => HtmlElementView.fromTagName(
  tagName: 'iframe',
  onElementCreated: (element) {
    (element as web.HTMLIFrameElement)
      ..title = 'Trailer'
      ..allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture'
      // YouTube refuses to play when it can not see which site embeds it.
      ..referrerPolicy = 'strict-origin-when-cross-origin'
      ..src =
          'https://www.youtube-nocookie.com/embed/$youtubeId?autoplay=1&hl=id'
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%';
  },
);
