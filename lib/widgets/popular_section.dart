import 'package:flutter/material.dart';
import '../data/tmdb_service.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import '../pages/movie_list_page.dart';

class PopularSection extends StatefulWidget {
  const PopularSection({super.key});

  @override
  State<PopularSection> createState() => _PopularSectionState();
}

class _PopularSectionState extends State<PopularSection> {
  late Future<List<Movie>> futureMovies;

  @override
  void initState() {
    super.initState();
    futureMovies = TMDBService().getPopularMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.local_fire_department, color: Color(0xFFEF4444)),
                  SizedBox(width: 8),
                  Text(
                    "Populer Minggu Ini",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MovieListPage(
                        title: "Film Populer",
                        fetchMovies: () => TMDBService().getPopularMovies(),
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
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
              }
              final movies = snapshot.data ?? [];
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
                    popular: true,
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
}