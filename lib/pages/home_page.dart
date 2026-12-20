import 'package:flutter/material.dart';
import 'dart:math';

import '../widgets/navbar.dart';
import '../widgets/hero_section.dart';
import '../widgets/filter_section.dart';
import '../widgets/popular_section.dart';
import '../widgets/favorite_section.dart';
import '../widgets/filtered_movies_section.dart';
import '../widgets/single_recommendation.dart';
import '../data/tmdb_service.dart';
import '../models/movie.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String filterGenre = "Semua Genre";
  String filterYear = "Semua Tahun";
  String filterCountry = "Semua Negara";
  String filterContentType = "Live Action";
  String filterSearch = "";

  Movie? recommendedMovie;
  bool isLoading = false;

  Future<void> _getRecommendation() async {
    setState(() => isLoading = true);

    try {
      final movies1 = await TMDBService().getPopularMovies(page: 1);
      final movies2 = await TMDBService().getPopularMovies(page: 2);
      final all = [...movies1, ...movies2];
      final random = all[Random().nextInt(all.length)];

      setState(() {
        recommendedMovie = random;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const NavBar(),
            const SizedBox(height: 24),

            HeroSection(onShufflePressed: _getRecommendation),

            // Tambah jarak besar agar tombol tidak dekat dengan filter
            const SizedBox(height: 80),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: CircularProgressIndicator(color: Colors.red),
              ),

            if (recommendedMovie != null)
              SingleRecommendation(
                movie: recommendedMovie!,
                onNewRecommendation: _getRecommendation,
              ),

            // Filter sekarang punya jarak cukup dari tombol shuffle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: FilterSection(
                onFilterChanged: (g, y, c, ct, s) {
                  setState(() {
                    filterGenre = g;
                    filterYear = y;
                    filterCountry = c;
                    filterContentType = ct;
                    filterSearch = s;
                  });
                },
              ),
            ),

            FilteredMoviesSection(
              selectedGenre: filterGenre,
              selectedYear: filterYear,
              selectedCountry: filterCountry,
              selectedContentType: filterContentType,
              searchQuery: filterSearch,
            ),

            const SizedBox(height: 36),
            const PopularSection(),
            const SizedBox(height: 48),
            const FavoriteSection(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}