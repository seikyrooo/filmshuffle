import 'package:flutter/material.dart';
import 'shuffle_button.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback onShufflePressed;

  const HeroSection({super.key, required this.onShufflePressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24), // Tambah padding atas-bawah biar lega
      child: Column(
        children: [
          const SizedBox(height: 40), // Jarak dari navbar
          const Text(
            "Bingung mau nonton apa hari ini?",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              height: 1.3,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Dapatkan rekomendasi film acak hanya dengan sekali klik.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 40), // Jarak sebelum tombol
          ShuffleButton(onPressed: onShufflePressed), // ← TOMBOl KEMBALI DI SINI!
          const SizedBox(height: 60), // Jarak besar ke filter di bawah
        ],
      ),
    );
  }
}