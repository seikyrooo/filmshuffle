// lib/widgets/single_recommendation.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../widgets/movie_detail_modal.dart';
import '../services/favorite_service.dart';
import '../providers/auth_provider.dart';
import '../widgets/login_modal.dart';

class SingleRecommendation extends ConsumerStatefulWidget {
  final Movie movie;
  final VoidCallback onNewRecommendation;

  const SingleRecommendation({
    super.key,
    required this.movie,
    required this.onNewRecommendation,
  });

  @override
  ConsumerState<SingleRecommendation> createState() => _SingleRecommendationState();
}

class _SingleRecommendationState extends ConsumerState<SingleRecommendation> {
  bool isFavorite = false;

  Future<void> _checkFavorite() async {
    // Cek dari Firestore (via FavoriteService)
    final status = await FavoriteService().isFavorite(widget.movie.id);
    if (mounted) {
      setState(() => isFavorite = status);
    }
  }

    @override
  void initState() {
    super.initState();
    _checkFavorite(); // ← Ini sudah pakai Firestore
  }

  @override
  void didUpdateWidget(covariant SingleRecommendation oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Jika movie berubah, reset dan cek ulang favorite
    if (oldWidget.movie.id != widget.movie.id) {
      _checkFavorite();
    }
  }

  Future<void> _toggleFavorite() async {
    final user = ref.read(authStateProvider).value;

    if (user == null) {
      // Belum login → tampilkan modal login
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => LoginModal(
            onLoginSuccess: (_) async {
              // Setelah login sukses, coba toggle lagi
              await _toggleFavorite();
            },
            onSkipLogin: () {},
          ),
        );
      }
      return;
    }

    // Sudah login → toggle di Firestore
    try {
      if (isFavorite) {
        await FavoriteService().removeFavorite(widget.movie.id);
      } else {
        await FavoriteService().addFavorite(widget.movie.id);
      }
      if (mounted) {
        setState(() => isFavorite = !isFavorite);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.watch(authStateProvider).value != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 40),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2332),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                widget.movie.fullPosterUrl.isEmpty
                    ? 'https://via.placeholder.com/220x330?text=No+Image'
                    : widget.movie.fullPosterUrl,
                width: 220,
                height: 330,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 32),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.movie.title,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text("Movie", style: TextStyle(color: Colors.white, fontSize: 13)),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        widget.movie.releaseDate.substring(0, 4),
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(width: 14),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      Text(
                        " ${widget.movie.voteAverage.toStringAsFixed(1)}",
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.movie.overview.isEmpty ? "Tidak ada sinopsis." : widget.movie.overview,
                    style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: widget.onNewRecommendation,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text("Coba Lagi"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white38),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => MovieDetailModal(movie: widget.movie),
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("Trailer"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _toggleFavorite,
                        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, size: 18),
                        label: Text(isFavorite ? "Hapus Favorit" : "Tambah Favorit"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: isFavorite ? Colors.redAccent : Colors.white38),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}