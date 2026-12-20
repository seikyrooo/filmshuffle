import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import '../providers/movie_providers.dart';
import '../theme.dart';
import '../widgets/film_strip.dart';
import '../widgets/filter_section.dart';
import '../widgets/movie_row.dart';
import '../widgets/navbar.dart';
import '../widgets/page_footer.dart';
import '../widgets/page_frame.dart';
import '../widgets/problem.dart';
import '../widgets/shuffle_button.dart';
import '../widgets/single_recommendation.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toTop() {
    if (!_scroll.hasClients || _scroll.offset == 0) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.widthOf(context);
    final phone = width < phoneLayout;
    final filter = ref.watch(filterProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NavBar(),
              PageFrame(
                child: width >= wideLayout
                    ? const _WideTop()
                    : phone
                    ? const _PhoneTop()
                    : const _MediumTop(),
              ),
              if (!filter.isDefault)
                MovieRow(
                  title: 'Sesuai pilihanmu',
                  movies: ref.watch(matchesProvider),
                  emptyText: 'Tidak ada yang cocok dengan pilihan ini.',
                  path: Paths.matches,
                  onRetry: () => ref.invalidate(matchesProvider),
                ),
              MovieRow(
                title: 'Populer minggu ini',
                movies: ref.watch(popularProvider),
                emptyText: 'Belum ada data.',
                path: Paths.popular,
                onRetry: () => ref.invalidate(popularProvider),
              ),
              MovieRow(
                title: 'Favoritku',
                movies: ref.watch(favoriteMoviesProvider(MovieRow.most)),
                emptyText: 'Tekan hati di poster untuk menyimpan film di sini.',
                path: Paths.favorites,
                onRetry: () =>
                    ref.read(favoritesProvider.notifier).retry(MovieRow.most),
              ),
              const PageFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: phone ? _PhoneBar(onShuffle: _toTop) : null,
    );
  }
}

/// The filter, the film strip and the details side by side.
class _WideTop extends StatelessWidget {
  const _WideTop();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 380,
          child: _ReadFirst(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Bingung mau\nnonton apa\nhari ini?',
                    style: display(56),
                  ),
                ),
                const SizedBox(height: 24),
                const FilterSection(),
                const SizedBox(height: 16),
                const ShuffleButton(),
              ],
            ),
          ),
        ),
        const SizedBox(width: 48),
        const Expanded(child: _Result(posterWidth: 300, height: 600)),
      ],
    ),
  );
}

/// Keeps the Tab key and screen readers in this column until its end. They would otherwise
/// go from left to right, line by line.
class _ReadFirst extends StatelessWidget {
  const _ReadFirst(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    child: Semantics(container: true, explicitChildNodes: true, child: child),
  );
}

class _MediumTop extends StatelessWidget {
  const _MediumTop();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 8),
      Semantics(
        header: true,
        child: Text('Bingung mau nonton apa hari ini?', style: display(44)),
      ),
      const SizedBox(height: 20),
      const FilterSection(),
      const SizedBox(height: 16),
      const ShuffleButton(),
      const SizedBox(height: 32),
      const _Result(posterWidth: 220, height: 440),
    ],
  );
}

/// The film comes first, the filter waits behind a button at the bottom.
class _PhoneTop extends StatelessWidget {
  const _PhoneTop();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text('Bingung mau nonton\napa hari ini?', style: display(32)),
      ),
      const SizedBox(height: 16),
      const _Result(posterWidth: 180, height: 300, stacked: true),
    ],
  );
}

class _PhoneBar extends ConsumerWidget {
  const _PhoneBar({required this.onShuffle});

  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(filterProvider).activeCount;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Palette.ink,
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        const FilterSection(),
                        ShuffleButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onShuffle();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                icon: const Icon(Icons.tune, size: 20),
                label: Text(active == 0 ? 'Filter' : 'Filter ($active)'),
              ),
              Expanded(child: ShuffleButton(onPressed: onShuffle)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The film strip with what it stopped at.
class _Result extends ConsumerStatefulWidget {
  const _Result({
    required this.posterWidth,
    required this.height,
    this.stacked = false,
  });

  final double posterWidth;
  final double height;

  /// Details below the strip instead of next to it.
  final bool stacked;

  @override
  ConsumerState<_Result> createState() => _ResultState();
}

class _ResultState extends ConsumerState<_Result> {
  /// The title at which the strip came to rest. It trails the state while the strip runs.
  Movie? _shown;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shuffleProvider);
    if (state.phase == ShufflePhase.done) _shown = state.shuffle?.pick;
    // Asked for while the strip still runs, so the details are there when it stops.
    if (state.shuffle?.pick.key case final key?) {
      ref.listen(detailsProvider(key), (_, _) {});
    }

    final strip = SizedBox(
      height: widget.height,
      child: FilmStrip(
        shuffle: state.shuffle,
        posterWidth: widget.posterWidth,
        onStop: ref.read(shuffleProvider.notifier).landed,
      ),
    );
    final details = switch (state.phase) {
      ShufflePhase.nothing => const Text(
        'Tidak ada yang cocok dengan pilihan ini. Coba longgarkan tahun, negara, atau genrenya.',
      ),
      ShufflePhase.failed => Problem(
        state.error!,
        onRetry: ref.read(shuffleProvider.notifier).spin,
      ),
      // The old details keep their place, so the rest of the page does not jump.
      _ => ExcludeSemantics(
        excluding: state.busy,
        child: IgnorePointer(
          ignoring: state.busy,
          child: AnimatedOpacity(
            opacity: state.busy ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            child: _shown == null
                ? const SizedBox(height: 300)
                : SingleRecommendation(_shown!),
          ),
        ),
      ),
    };

    if (widget.stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: strip),
          const SizedBox(height: 20),
          details,
        ],
      );
    }
    return Row(
      children: [
        strip,
        const SizedBox(width: 40),
        Expanded(child: details),
      ],
    );
  }
}
