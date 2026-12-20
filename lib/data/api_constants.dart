class ApiConstants {
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String apiKey = String.fromEnvironment('TMDB_API_KEY');
  
  // Tambahkan ini! Base URL untuk gambar poster TMDB
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  
  // Opsional: ukuran lain kalau butuh (w780 untuk lebih besar, original untuk full)
  // static const String imageBaseUrlOriginal = 'https://image.tmdb.org/t/p/original';
}