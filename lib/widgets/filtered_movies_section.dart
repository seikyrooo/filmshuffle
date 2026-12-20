import 'package:flutter/material.dart';
import '../data/tmdb_service.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import '../pages/movie_list_page.dart'; // Pastikan file ini sudah ada

class FilteredMoviesSection extends StatefulWidget {
  final String selectedGenre;
  final String selectedYear;
  final String selectedCountry;
  final String selectedContentType;
  final String searchQuery;

  const FilteredMoviesSection({
    super.key,
    required this.selectedGenre,
    required this.selectedYear,
    required this.selectedCountry,
    required this.selectedContentType,
    required this.searchQuery,
  });

  @override
  State<FilteredMoviesSection> createState() => _FilteredMoviesSectionState();
}

class _FilteredMoviesSectionState extends State<FilteredMoviesSection> {
  late Future<List<Movie>> futureMovies;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  @override
  void didUpdateWidget(covariant FilteredMoviesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedGenre != widget.selectedGenre ||
        oldWidget.selectedYear != widget.selectedYear ||
        oldWidget.selectedCountry != widget.selectedCountry ||
        oldWidget.selectedContentType != widget.selectedContentType ||
        oldWidget.searchQuery != widget.searchQuery) {
      _loadMovies();
    }
  }

  void _loadMovies() {
    int? genreId = TMDBService.genreMap[widget.selectedGenre];
    int? year = widget.selectedYear == "Semua Tahun" ? null : int.tryParse(widget.selectedYear);
    String? region = TMDBService.countryMap[widget.selectedCountry];

    // Khusus Anime
    if (widget.selectedContentType == "Anime") {
      genreId = 16; // Animation
      region = region ?? "JP";
    }

    futureMovies = TMDBService().discoverMovies(
      query: widget.searchQuery,
      genreId: genreId,
      year: year,
      region: region,
    );
  }

  bool get hasFilter =>
      widget.searchQuery.isNotEmpty ||
      widget.selectedGenre != "Semua Genre" ||
      widget.selectedYear != "Semua Tahun" ||
      widget.selectedCountry != "Semua Negara" ||
      widget.selectedContentType != "Live Action";

  String get sectionTitle =>
      widget.searchQuery.isNotEmpty
          ? 'Hasil Pencarian: "${widget.searchQuery}"'
          : "Rekomendasi Berdasarkan Filter";

  @override
  Widget build(BuildContext context) {
    if (!hasFilter) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.filter_list, color: Color(0xFFEF4444)),
                  const SizedBox(width: 8),
                  Text(
                    sectionTitle,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MovieListPage(
                        title: sectionTitle,
                        fetchMovies: () => _loadMoviesFull(), // Ambil data lengkap
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Lihat Semua →",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 320,
          child: FutureBuilder<List<Movie>>(
            future: futureMovies,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.red));
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    snapshot.hasError ? "Error: ${snapshot.error}" : "Tidak ada film yang ditemukan",
                    style: const TextStyle(color: Colors.white70),
                  ),
                );
              }
              final movies = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                scrollDirection: Axis.horizontal,
                itemCount: movies.length.clamp(0, 10), // Tampilkan max 10 di home
                itemBuilder: (context, index) {
                  final movie = movies[index];
                  return MovieCard(
                    title: movie.title,
                    imageUrl: movie.fullPosterUrl.isEmpty
                        ? 'https://via.placeholder.com/500x750?text=No+Image'
                        : movie.fullPosterUrl,
                    popular: false,
                    movie: movie,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Fungsi terpisah untuk load data lengkap di halaman "Lihat Semua"
  Future<List<Movie>> _loadMoviesFull() async {
    int? genreId = TMDBService.genreMap[widget.selectedGenre];
    int? year = widget.selectedYear == "Semua Tahun" ? null : int.tryParse(widget.selectedYear);
    String? region = TMDBService.countryMap[widget.selectedCountry];

    if (widget.selectedContentType == "Anime") {
      genreId = 16;
      region = region ?? "JP";
    }

    return TMDBService().discoverMovies(
      query: widget.searchQuery,
      genreId: genreId,
      year: year,
      region: region,
    );
  }
}