import 'package:flutter/material.dart';
import '../pages/movie_list_page.dart';
import '../services/favorite_service.dart';

class ProfileDropdown extends StatelessWidget {
  final String userName;
  final VoidCallback onLogout; // Callback logout dari parent (Navbar)

  const ProfileDropdown({
    super.key,
    required this.userName,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: const Color(0xFF1A2332),
      child: CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFFEF4444),
        child: Text(
          userName.isNotEmpty ? userName[0].toUpperCase() : "T",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      itemBuilder: (context) => [
        // Header nama user (tidak bisa diklik)
        PopupMenuItem<int>(
          enabled: false,
          child: Text(
            userName,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
        const PopupMenuDivider(height: 1),

        // Favorite
        PopupMenuItem<int>(
          value: 1,
          child: const Row(
            children: [
              Icon(Icons.favorite_border, color: Colors.white70),
              SizedBox(width: 12),
              Text("Favorite", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),

        const PopupMenuDivider(height: 1),

        // Logout
        PopupMenuItem<int>(
          value: 2,
          child: const Row(
            children: [
              Icon(Icons.logout, color: Colors.redAccent),
              SizedBox(width: 12),
              Text("Keluar", style: TextStyle(color: Colors.redAccent)),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        if (value == 1) {
          // Buka halaman Favorite
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovieListPage(
                title: "Favoritku",
                fetchMovies: () => FavoriteService().getFavoriteMovies(),
              ),
            ),
          );
        } else if (value == 2) {
          // Logout
          onLogout(); // Panggil callback logout dari Navbar
        }
      },
    );
  }
}