// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream untuk pantau status login (digunakan untuk UI)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // User saat ini
  User? get currentUser => _auth.currentUser;

  // Register (buat akun baru + kirim verifikasi email)
  Future<String?> register(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Kirim email verifikasi otomatis
      await credential.user?.sendEmailVerification();

      return null; // Sukses, return null (tidak ada error)
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Registrasi gagal';
    } catch (e) {
      return e.toString();
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Cek apakah email sudah diverifikasi
      if (!credential.user!.emailVerified) {
        // Opsional: kirim ulang verifikasi jika belum
        await credential.user?.sendEmailVerification();
        return 'Email belum diverifikasi. Cek inbox/spam, kami kirim ulang link.';
      }

      return null; // Sukses
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login gagal';
    } catch (e) {
      return e.toString();
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Resend verifikasi email (jika user minta)
  Future<String?> resendVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      try {
        await user.sendEmailVerification();
        return null;
      } catch (e) {
        return e.toString();
      }
    }
    return 'User tidak ditemukan atau sudah diverifikasi.';
  }
}