import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../focus.dart';
import '../theme.dart';
import 'page_frame.dart';

/// The bar on top of every page: name and search.
class NavBar extends StatelessWidget {
  const NavBar({super.key, this.query});

  /// Filled in on the search page.
  final String? query;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.widthOf(context) < phoneLayout;
    final home = Semantics(
      link: true,
      child: FocusRing(
        child: InkWell(
          focusColor: Colors.transparent,
          onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'FilmShuffle',
              style: display(28).copyWith(color: Palette.red),
            ),
          ),
        ),
      ),
    );

    return PageFrame(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: phone && query != null
            ? Row(
                spacing: 8,
                children: [
                  const BackButton(),
                  Expanded(child: _SearchField(query!)),
                ],
              )
            : Row(
                spacing: 12,
                children: [
                  Expanded(
                    // Shrinks rather than push the search off a small phone.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: home,
                    ),
                  ),
                  if (phone)
                    IconButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, Paths.search('')),
                      icon: const Icon(Icons.search),
                      tooltip: 'Cari',
                    )
                  else
                    SizedBox(width: 340, child: _SearchField(query ?? '')),
                ],
              ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField(this.query);

  final String query;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final _text = TextEditingController(text: widget.query);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _search(String text) {
    final query = text.trim();
    if (query.isEmpty || query == widget.query) return;
    final path = Paths.search(query);
    // One search page is enough to go back through.
    if (ModalRoute.of(context)?.settings.name?.startsWith('/cari') ?? false) {
      Navigator.pushReplacementNamed(context, path);
    } else {
      Navigator.pushNamed(context, path);
    }
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    autofocus: ModalRoute.of(context)?.settings.name == Paths.search(''),
    textInputAction: TextInputAction.search,
    onSubmitted: _search,
    decoration: const InputDecoration(
      hintText: 'Cari judul, aktor, atau sutradara',
      prefixIcon: Icon(Icons.search, size: 20),
      isDense: true,
    ),
  );
}
