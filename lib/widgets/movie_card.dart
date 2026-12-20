// lib/widgets/movie_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../services/favorite_service.dart';
import '../providers/auth_provider.dart'; // ← Import ini
import 'movie_detail_modal.dart';
import 'login_modal.dart';

class MovieCard extends ConsumerStatefulWidget {
  final String title;
  final String imageUrl;
  final bool popular;
  final Movie? movie;

  const MovieCard({
    super.key,
    required this.title,
    required this.imageUrl,
    this.popular = false,
    this.movie,
  });

  @override
  ConsumerState<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends ConsumerState<MovieCard> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  // Load status favorite dari Firestore
  Future<void> _loadFavoriteStatus() async {
    if (widget.movie == null) return;

    final status = await FavoriteService().isFavorite(widget.movie!.id);
    if (mounted) {
      setState(() => isFavorite = status);
    }
  }

  // Toggle favorite
  Future<void> _toggleFavorite() async {
    final authState = ref.read(authStateProvider);
    final user = authState.value;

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
        await FavoriteService().removeFavorite(widget.movie!.id);
      } else {
        await FavoriteService().addFavorite(widget.movie!.id);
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
    final authState = ref.watch(authStateProvider);
    final isLoggedIn = authState.value != null;

    return GestureDetector(
      onTap: widget.movie != null
          ? () {
              showDialog(
                context: context,
                builder: (context) => MovieDetailModal(movie: widget.movie!),
              );
            }
          : null,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1724),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  widget.imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (ctx, child, progress) {
                    return progress == null
                        ? child
                        : Container(
                            color: Colors.black26,
                            child: const Center(child: CircularProgressIndicator(color: Colors.white54)),
                          );
                  },
                  errorBuilder: (ctx, err, stack) => Container(
                    color: Colors.black26,
                    child: const Icon(Icons.broken_image, color: Colors.white38, size: 48),
                  ),
                ),
              ),

              if (widget.popular)
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department, size: 14, color: Colors.white),
                        SizedBox(width: 6),
                        Text("Populer", style: TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                ),

              // Heart icon
              Positioned(
                right: 12,
                top: 12,
                child: GestureDetector(
                  onTap: widget.movie != null ? _toggleFavorite : null,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF0F1724).withOpacity(0.7),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: isFavorite
                          ? Colors.redAccent
                          : (isLoggedIn ? Colors.white70 : Colors.white38),
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}