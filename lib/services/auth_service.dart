import 'package:firebase_auth/firebase_auth.dart';

typedef Account = ({String id, String email});

/// A sign-in problem, worded for the person who has to solve it.
class AuthProblem implements Exception {
  const AuthProblem(this.message);

  final String message;
}

abstract interface class AuthService {
  /// The signed-in account, or null. An address that is not verified yet does not count.
  Stream<Account?> get changes;

  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> resetPassword(String email);
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<Account?> get changes => _auth.authStateChanges().map(
    (user) => user == null || !user.emailVerified
        ? null
        : (id: user.uid, email: user.email ?? ''),
  );

  @override
  Future<void> signIn(String email, String password) => _guard(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user!.emailVerified) return;
    await _sendVerification(credential.user!);
    throw const AuthProblem(
      'Email ini belum diverifikasi. Tautannya baru kami kirim lagi, cek juga folder spam.',
    );
  });

  @override
  Future<void> register(String email, String password) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _sendVerification(credential.user!);
  });

  @override
  Future<void> resetPassword(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> signOut() => _auth.signOut();

  /// Firebase signs an account in as soon as it exists. It has to wait for the link in the email.
  Future<void> _sendVerification(User user) async {
    try {
      await user.sendEmailVerification();
    } finally {
      await _auth.signOut();
    }
  }

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw AuthProblem(
        _messages[error.code] ?? 'Gagal (${error.code}). Coba lagi sebentar.',
      );
    }
  }

  static const _messages = {
    'invalid-credential': 'Email atau password salah.',
    'wrong-password': 'Email atau password salah.',
    'user-not-found': 'Email atau password salah.',
    'invalid-email': 'Alamat emailnya belum benar.',
    'email-already-in-use': 'Email ini sudah punya akun. Coba masuk.',
    'weak-password':
        'Password terlalu mudah ditebak. Pakai yang lebih panjang.',
    'user-disabled': 'Akun ini dinonaktifkan.',
    'too-many-requests': 'Terlalu banyak percobaan. Tunggu beberapa menit.',
    'network-request-failed': 'Tidak bisa terhubung. Cek koneksi internetmu.',
  };
}
