class ApiConstants {
  // Diteruskan ke TMDB oleh nginx, yang juga menambahkan API key-nya
  static const String baseUrl = '/tmdb';
  
  // Tambahkan ini! Base URL untuk gambar poster TMDB
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  
  // Opsional: ukuran lain kalau butuh (w780 untuk lebih besar, original untuk full)
  // static const String imageBaseUrlOriginal = 'https://image.tmdb.org/t/p/original';
}