import 'package:flutter/material.dart';

// Notifier global untuk memberitahu perubahan favorit
class FavoriteNotifier extends ChangeNotifier {
  void notify() {
    notifyListeners();
  }
}

// Instance global yang akan digunakan di seluruh app
final favoriteNotifier = FavoriteNotifier();