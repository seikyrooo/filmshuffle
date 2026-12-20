import 'package:flutter/material.dart';
import 'custom_search_bar.dart';

class FilterSection extends StatefulWidget {
  final Function(String genre, String year, String country, String contentType, String search) onFilterChanged;

  const FilterSection({super.key, required this.onFilterChanged});

  @override
  State<FilterSection> createState() => _FilterSectionState();
}

class _FilterSectionState extends State<FilterSection> {
  String genre = "Semua Genre";
  String year = "Semua Tahun";
  String country = "Semua Negara";
  String contentType = "Live Action";
  String searchQuery = "";

  final List<String> contentTypes = [
    "Live Action",
    "Anime",
    "Kartun Barat",
    "Series / TV Show",
    "Dokumenter",
    "Short Movie",
    "Variety Show",
  ];

  void _notifyParent() {
    widget.onFilterChanged(genre, year, country, contentType, searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dropdown row
        Row(
          children: [
            Expanded(
              child: _buildDropdown(genreItems, genre, (v) {
                setState(() => genre = v!);
                _notifyParent();
              }),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildDropdown(yearItems, year, (v) {
                setState(() => year = v!);
                _notifyParent();
              }),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildDropdown(countryItems, country, (v) {
                setState(() => country = v!);
                _notifyParent();
              }),
            ),
          ],
        ),

        const SizedBox(height: 18),

        const Text("Tipe Konten", style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(contentTypes.length, (i) {
            final bool active = contentTypes[i] == contentType;
            return GestureDetector(
              onTap: () {
                setState(() => contentType = contentTypes[i]);
                _notifyParent();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFFEF4444) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: const Color(0xFFEF4444).withOpacity(0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          )
                        ]
                      : null,
                ),
                child: Text(
                  contentTypes[i],
                  style: TextStyle(
                    color: active ? Colors.white : Colors.white70,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 18),
        const Text("Cari Film (opsional)", style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: CustomSearchBar(
            onSubmitted: (value) {
              searchQuery = value.trim();
              _notifyParent();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(List<String> items, String value, void Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1724),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: const Color(0xFF0A1220),
          value: items.contains(value) ? value : items.first,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(color: Colors.white)))).toList(),
          onChanged: onChanged,
          style: const TextStyle(color: Colors.white),
          iconEnabledColor: Colors.white70,
        ),
      ),
    );
  }

  List<String> get genreItems => ["Semua Genre", "Action", "Drama", "Comedy", "Romance", "Horror", "Sci-Fi", "Thriller"];
  List<String> get yearItems {
    final years = ["Semua Tahun"];
    for (var i = 0; i < 30; i++) years.add((2025 - i).toString());
    return years;
  }
  List<String> get countryItems => ["Semua Negara", "USA", "Indonesia", "Korea Selatan", "Jepang", "Inggris", "Prancis"];
}