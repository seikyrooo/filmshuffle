// lib/services/favorite_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart'; // untuk debugPrint jika perlu
import '../data/tmdb_service.dart';
import '../models/movie.dart';
import 'favorite_notifier.dart'; // tetap pakai untuk notify UI

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Cek apakah film sudah favorit (di Firestore)
  Future<bool> isFavorite(int movieId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final docRef = _firestore.collection('favorites').doc('${user.uid}_$movieId');
    final doc = await docRef.get();
    return doc.exists;
  }

  // Ambil semua ID favorit user saat ini (real-time stream)
  Stream<List<int>> getFavoriteIds() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc['movieId'] as int).toList());
  }

  // Tambah favorit ke Firestore
  Future<void> addFavorite(int movieId) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Harus login terlebih dahulu';

    final docId = '${user.uid}_$movieId';
    await _firestore.collection('favorites').doc(docId).set({
      'userId': user.uid,
      'movieId': movieId,
      'addedAt': FieldValue.serverTimestamp(),
    });

    favoriteNotifier.notify(); // Beritahu UI untuk refresh
  }

  // Hapus favorit dari Firestore
  Future<void> removeFavorite(int movieId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docId = '${user.uid}_$movieId';
    await _firestore.collection('favorites').doc(docId).delete();

    favoriteNotifier.notify(); // Beritahu UI
  }

  // Ambil detail film favorit dari TMDB berdasarkan list ID
  Future<List<Movie>> getFavoriteMovies() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    // Ambil list ID favorit dari Firestore
    final snapshot = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: user.uid)
        .get();

    final ids = snapshot.docs.map((doc) => doc['movieId'] as int).toList();
    if (ids.isEmpty) return [];

    final tmdb = TMDBService();
    final List<Movie> movies = [];

    for (final id in ids) {
      try {
        final movie = await tmdb.getMovieDetails(id);
        movies.add(movie);
      } catch (e) {
        debugPrint("Error loading favorite movie $id: $e");
      }
    }

    return movies;
  }
}