import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/favorite_service.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import '../pages/movie_list_page.dart';
import '../providers/auth_provider.dart';
import '../data/tmdb_service.dart'; // Pastikan import ini

class FavoriteSection extends ConsumerWidget {
  const FavoriteSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.favorite, color: Color(0xFFEF4444)),
                  SizedBox(width: 8),
                  Text(
                    "Favoritku",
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
                        title: "Favoritku",
                        fetchMovies: () => FavoriteService().getFavoriteMovies(),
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
          child: StreamBuilder<List<int>>(
            stream: FavoriteService().getFavoriteIds(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.red));
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.red)));
              }
              final favoriteIds = snapshot.data ?? [];
              if (favoriteIds.isEmpty || user == null) {
                return const Center(
                  child: Text(
                    "Belum ada film di favoritku",
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return FutureBuilder<List<Movie>>(
                future: _fetchFavoriteMovies(favoriteIds),
                builder: (context, movieSnapshot) {
                  if (movieSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.red));
                  }
                  final movies = movieSnapshot.data ?? [];
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    scrollDirection: Axis.horizontal,
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return MovieCard(
                        title: movie.title,
                        imageUrl: movie.fullPosterUrl.isEmpty ? 'https://via.placeholder.com/500x750?text=No+Image' : movie.fullPosterUrl,
                        popular: false,
                        movie: movie,
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<List<Movie>> _fetchFavoriteMovies(List<int> ids) async {
    final tmdb = TMDBService(); // ← instance TMDBService
    final List<Movie> movies = [];
    for (final id in ids) {
      try {
        final movie = await tmdb.getMovieDetails(id);
        movies.add(movie);
      } catch (e) {
        debugPrint("Error loading movie $id: $e");
      }
    }
    return movies;
  }
}