import 'package:flutter/material.dart';
import '../data/tmdb_service.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';

class MovieListPage extends StatefulWidget {
  final String title;
  final Future<List<Movie>> Function() fetchMovies;

  const MovieListPage({
    super.key,
    required this.title,
    required this.fetchMovies,
  });

  @override
  State<MovieListPage> createState() => _MovieListPageState();
}

class _MovieListPageState extends State<MovieListPage> {
  late Future<List<Movie>> futureMovies;

  @override
  void initState() {
    super.initState();
    futureMovies = widget.fetchMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Movie>>(
        future: futureMovies,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.red));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          final movies = snapshot.data ?? [];

          return Padding(
            padding: const EdgeInsets.all(40),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5, // Sesuaikan dengan layar web lebar
                crossAxisSpacing: 24,
                mainAxisSpacing: 32,
                childAspectRatio: 2 / 3, // Rasio poster film
              ),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return MovieCard(
                  title: movie.title,
                  imageUrl: movie.fullPosterUrl.isEmpty
                      ? 'https://via.placeholder.com/500x750?text=No+Image'
                      : movie.fullPosterUrl,
                  popular: widget.title.contains("Populer"),
                  movie: movie,
                );
              },
            ),
          );
        },
      ),
    );
  }
}