import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  Set<String> get favorites => _favorites;
  int get count => _favorites.length;

  bool isFavorite(String candiName) => _favorites.contains(candiName);

  // Muat favorit dari penyimpanan lokal (dipanggil saat sign in / app dibuka)
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _favorites
      ..clear()
      ..addAll(prefs.getStringList('favorites') ?? []);
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites.toList());
  }

  void toggle(String candiName) {
    if (_favorites.contains(candiName)) {
      _favorites.remove(candiName);
    } else {
      _favorites.add(candiName);
    }
    notifyListeners();
    _save();
  }

  // Dipanggil saat sign out: kosongkan tampilan, data tetap tersimpan
  void clearAll() {
    _favorites.clear();
    notifyListeners();
  }
}