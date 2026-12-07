import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/crypto_helper.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';
  String _profileImagePath = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;
  String get profileImagePath => _profileImagePath;

  // Dipanggil saat aplikasi dibuka: ambil dan dekripsi data dari SharedPreferences
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isSignedIn = prefs.getBool('isSignedIn') ?? false;

    if (_isSignedIn) {
      final data = await CryptoHelper.readUser();
      if (data == null) {
        _isSignedIn = false;
      } else {
        _username = data['username'] ?? '';
        _fullName = data['fullname'] ?? '';
        _profileImagePath = prefs.getString('profile_image_path') ?? '';
      }
    }
    notifyListeners();
  }

  Future<void> signIn(String username, String fullName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', true);
    _isSignedIn = true;
    _username = username;
    _fullName = fullName;
    _profileImagePath = prefs.getString('profile_image_path') ?? '';
    notifyListeners();
  }

  // Sign out: isSignedIn jadi false, nilai di aplikasi dikosongkan.
  // Data terenkripsi tetap tersimpan supaya bisa sign in lagi.
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    _profileImagePath = '';
    notifyListeners();
  }

  // Ubah nama lengkap (dienkripsi lalu disimpan)
  Future<void> updateFullName(String newName) async {
    final ok = await CryptoHelper.updateName(newName);
    if (ok) {
      _fullName = newName;
      notifyListeners();
    }
  }

  // Simpan path foto profil
  Future<void> setProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', path);
    _profileImagePath = path;
    notifyListeners();
  }
}