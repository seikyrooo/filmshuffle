import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'login_modal.dart';
import 'profile_dropdown.dart';
import '../services/favorite_notifier.dart';
import '../providers/auth_provider.dart';

class NavBar extends ConsumerStatefulWidget {
  const NavBar({super.key});

  @override
  ConsumerState<NavBar> createState() => _NavBarState();
}

class _NavBarState extends ConsumerState<NavBar> {
  // Tidak perlu initState untuk load state lagi, karena Riverpod handle real-time

  void _showLoginModal() {
    showDialog(
      context: context,
      builder: (ctx) => LoginModal(
        onLoginSuccess: (String email) {
          // Tidak perlu simpan manual lagi, Firebase + Riverpod sudah handle
        },
        onSkipLogin: () {
          // Tetap guest
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final userEmail = ref.watch(userEmailProvider);

    final isLoggedIn = authState.value != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo (tetap sama)
          Row(
            children: const [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFF0B1020),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.movie_filter, color: Color(0xFFEF4444), size: 22),
                ),
              ),
              SizedBox(width: 12),
              Text(
                'FilmShuffle',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          // Login atau Profil
          authState.when(
            data: (_) {
              if (isLoggedIn) {
                return ProfileDropdown(
                  userName: userEmail ?? 'User',
                  onLogout: () async {
                    await ref.read(authServiceProvider).logout();
                    favoriteNotifier.notify(); // Hapus cache lokal jika perlu
                  },
                );
              } else {
                return ElevatedButton.icon(
                  onPressed: _showLoginModal,
                  icon: const Icon(Icons.login, size: 16),
                  label: const Text('Login / Profil'),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: Colors.white.withOpacity(0.07)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    foregroundColor: Colors.white,
                  ),
                );
              }
            },
            loading: () => const CircularProgressIndicator(color: Colors.white),
            error: (_, __) => ElevatedButton.icon(
              onPressed: _showLoginModal,
              icon: const Icon(Icons.login, size: 16),
              label: const Text('Login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}