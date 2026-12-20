import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../data/tmdb_service.dart';
import '../models/movie.dart';
import '../services/favorite_service.dart';
import '../providers/auth_provider.dart';
import 'login_modal.dart';

class MovieDetailModal extends ConsumerStatefulWidget {
  final Movie movie;

  const MovieDetailModal({super.key, required this.movie});

  @override
  ConsumerState<MovieDetailModal> createState() => _MovieDetailModalState();
}

class _MovieDetailModalState extends ConsumerState<MovieDetailModal> {
  YoutubePlayerController? _controller;
  bool isTrailerLoading = true;
  String? trailerKey;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadTrailer();
    _checkFavorite();
  }

  Future<void> _loadTrailer() async {
    trailerKey = await TMDBService().getTrailerKey(widget.movie.id, language: 'en-US');
    if (trailerKey != null && mounted) {
      _controller = YoutubePlayerController.fromVideoId(
        videoId: trailerKey!,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          mute: false,
          loop: false,
        ),
      );
    }
    if (mounted) setState(() => isTrailerLoading = false);
  }

  Future<void> _checkFavorite() async {
    final status = await FavoriteService().isFavorite(widget.movie.id);
    if (mounted) setState(() => isFavorite = status);
  }

  Future<void> _toggleFavorite() async {
    final user = ref.read(authStateProvider).value;

    if (user == null) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => LoginModal(
            onLoginSuccess: (_) async {
              await _toggleFavorite(); // Coba toggle lagi setelah login
            },
            onSkipLogin: () {},
          ),
        );
      }
      return;
    }

    try {
      if (isFavorite) {
        await FavoriteService().removeFavorite(widget.movie.id);
      } else {
        await FavoriteService().addFavorite(widget.movie.id);
      }
      if (mounted) setState(() => isFavorite = !isFavorite);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    }
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.watch(authStateProvider).value != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2332),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.movie.fullPosterUrl.isEmpty ? 'https://via.placeholder.com/300x450' : widget.movie.fullPosterUrl,
                width: 300,
                height: 450,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 30),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.movie.title,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFEF4444), borderRadius: BorderRadius.circular(20)),
                        child: const Text("Movie", style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      Text(widget.movie.releaseDate.substring(0, 4), style: const TextStyle(color: Colors.white70)),
                      const SizedBox(width: 12),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      Text(" ${widget.movie.voteAverage.toStringAsFixed(1)}", style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.movie.overview.isEmpty ? "Tidak ada sinopsis." : widget.movie.overview,
                    style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: trailerKey == null
                            ? null
                            : () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => Dialog(
                                    backgroundColor: Colors.transparent,
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 900, maxHeight: 600),
                                            child: YoutubePlayer(controller: _controller!, aspectRatio: 16 / 9),
                                          ),
                                        ),
                                        Positioned(
                                          right: 20,
                                          top: 20,
                                          child: IconButton(
                                            icon: const Icon(Icons.close, color: Colors.white, size: 30),
                                            onPressed: () => Navigator.pop(ctx),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("Trailer"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: _toggleFavorite,
                        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                        label: Text(isFavorite ? "Hapus dari Favoritku" : "Tambah ke Favoritku"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFavorite ? Colors.grey[700] : const Color(0xFFEF4444),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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