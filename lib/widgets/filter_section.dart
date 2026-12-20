import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../focus.dart';
import '../models/film_filter.dart';
import '../providers/movie_providers.dart';
import '../theme.dart';

/// The choices that narrow down both the shuffle and the list of matches.
class FilterSection extends ConsumerWidget {
  const FilterSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(filterProvider);
    final media = filter.kind.media;
    final thisYear = DateTime.now().year;
    void change(FilmFilter next) =>
        ref.read(filterProvider.notifier).change(next);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in ContentKind.values)
              // Announced as one of several, not as a box to tick.
              MergeSemantics(
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  child: ChoiceChip(
                    label: Text(kind.label),
                    selected: filter.kind == kind,
                    onSelected: (_) => change(filter.withKind(kind)),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Choice(
          label: 'Genre',
          value: filter.genre,
          options: {
            for (final genre in Genre.listFor(media))
              genre: genre.labelFor(media),
          },
          onChanged: (genre) => change(filter.copyWith(genre: () => genre)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Choice(
                label: 'Tahun',
                value: filter.year,
                options: {
                  for (var year = thisYear; year > thisYear - 70; year--)
                    year: '$year',
                },
                onChanged: (year) => change(filter.copyWith(year: () => year)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Choice(
                label: 'Negara',
                value: filter.country,
                options: {
                  for (final country in Country.values) country: country.label,
                },
                onChanged: (country) =>
                    change(filter.copyWith(country: () => country)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FocusRing(
                child: CheckboxListTile(
                  value: filter.streaming,
                  onChanged: (value) =>
                      change(filter.copyWith(streaming: value)),
                  title: const Text('Ada di layanan streaming Indonesia'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  horizontalTitleGap: 4,
                  activeColor: Palette.text,
                  checkColor: Palette.navy,
                ),
              ),
            ),
            if (!filter.isDefault)
              IconButton(
                onPressed: () => change(const FilmFilter()),
                icon: const Icon(Icons.restart_alt),
                tooltip: 'Hapus semua filter',
              ),
          ],
        ),
      ],
    );
  }
}

class _Choice<T extends Object> extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T?>(
    // The field keeps its own state. A new key makes it follow a reset from outside.
    key: ValueKey((value, options.length)),
    initialValue: value,
    isExpanded: true,
    menuMaxHeight: 420,
    dropdownColor: Palette.panel,
    decoration: InputDecoration(labelText: label),
    items: [
      const DropdownMenuItem(child: Text('Semua')),
      for (final MapEntry(:key, value: text) in options.entries)
        DropdownMenuItem(
          value: key,
          child: Text(text, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: onChanged,
  );
}
