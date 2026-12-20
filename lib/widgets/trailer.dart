import 'package:material_ui/material_ui.dart';

import 'trailer_frame_stub.dart'
    if (dart.library.js_interop) 'trailer_frame_web.dart';

class TrailerButton extends StatelessWidget {
  const TrailerButton(this.youtubeId, {super.key});

  final String youtubeId;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () => showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                tooltip: 'Tutup trailer',
              ),
              Flexible(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: trailerFrame(youtubeId),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    icon: const Icon(Icons.play_arrow, size: 20),
    label: const Text('Trailer'),
  );
}
