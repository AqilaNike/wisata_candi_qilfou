import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';

// Semua proses enkripsi dan dekripsi data pengguna ada di sini,
// supaya bisa dipakai di Sign Up, Sign In, dan Profile.
class CryptoHelper {
  // Enkripsi data pengguna lalu simpan ke SharedPreferences
  static Future<void> saveUser({
    required String name,
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final encrypt.Key key = encrypt.Key.fromSecureRandom(32);
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encryptedName = encrypter.encrypt(name, iv: iv);
    final encryptedUsername = encrypter.encrypt(username, iv: iv);
    final encryptedPassword = encrypter.encrypt(password, iv: iv);

    // Simpan data terenkripsi (dalam bentuk base64) beserta key dan iv
    await prefs.setString('fullname', encryptedName.base64);
    await prefs.setString('username', encryptedUsername.base64);
    await prefs.setString('password', encryptedPassword.base64);
    await prefs.setString('key', key.base64);
    await prefs.setString('iv', iv.base64);
  }

  // Ambil data dari SharedPreferences lalu dekripsi.
  // Mengembalikan null jika data belum ada atau tidak valid.
  static Future<Map<String, String>?> readUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final encryptedName = prefs.getString('fullname') ?? '';
      final encryptedUsername = prefs.getString('username') ?? '';
      final encryptedPassword = prefs.getString('password') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (encryptedUsername.isEmpty ||
          encryptedPassword.isEmpty ||
          keyString.isEmpty ||
          ivString.isEmpty) {
        return null;
      }

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      return {
        'fullname': encryptedName.isEmpty
            ? ''
            : encrypter.decrypt64(encryptedName, iv: iv),
        'username': encrypter.decrypt64(encryptedUsername, iv: iv),
        'password': encrypter.decrypt64(encryptedPassword, iv: iv),
      };
    } catch (e) {
      // Data lama (belum terenkripsi) atau rusak
      return null;
    }
  }

  // Perbarui nama lengkap (dienkripsi dulu dengan key dan iv yang sama)
  static Future<bool> updateName(String newName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';
      if (keyString.isEmpty || ivString.isEmpty) return false;

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      final encryptedName = encrypter.encrypt(newName, iv: iv);
      await prefs.setString('fullname', encryptedName.base64);
      return true;
    } catch (e) {
      return false;
    }
  }
}
