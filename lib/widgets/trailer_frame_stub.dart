import 'package:flutter/widgets.dart';

/// Stands in for the iframe in tests, which do not run in a browser.
Widget trailerFrame(String youtubeId) => Text('YouTube $youtubeId');
