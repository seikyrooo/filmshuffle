import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'page_frame.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) => PageFrame(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        'FilmShuffle',
        style: display(28).copyWith(color: Palette.red),
      ),
    ),
  );
}
