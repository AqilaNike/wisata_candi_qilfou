import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;

  // Dipanggil sekali saat aplikasi dibuka
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isSignedIn = prefs.getBool('isSignedIn') ?? false;
    if (_isSignedIn) {
      _username = prefs.getString('username') ?? '';
      _fullName = prefs.getString('fullname') ?? '';
    }
    notifyListeners();
  }

  Future<void> signIn(String username, String fullName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', true);
    _isSignedIn = true;
    _username = username;
    _fullName = fullName;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    notifyListeners();
  }
}