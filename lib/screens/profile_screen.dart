import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Pilihan sumber gambar: Gallery atau Camera
  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Image Source',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _getImage(context, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _getImage(context, ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Ambil gambar lalu simpan path-nya (profile_image_path)
  Future<void> _getImage(BuildContext context, ImageSource source) async {
    final auth = context.read<AuthProvider>();
    final picker = ImagePicker();

    try {
      final XFile? picked = await picker.pickImage(source: source);
      if (picked != null) {
        await auth.setProfileImage(picked.path);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengambil gambar')),
      );
    }
  }

  // Ubah nama lengkap (dienkripsi sebelum disimpan)
  Future<void> _editFullName(BuildContext context, String current) async {
    final controller = TextEditingController(text: current);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Nama'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nama lengkap',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (newName != null && newName.isNotEmpty && context.mounted) {
      await context.read<AuthProvider>().updateFullName(newName);
    }
  }

  // Gambar profil: dari file (mobile) atau URL (web)
  ImageProvider _avatarImage(String path) {
    if (path.isEmpty) {
      return const AssetImage('images/placeholder_image.png');
    }
    return kIsWeb ? NetworkImage(path) : FileImage(File(path));
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    Color color,
    String label,
    String value, {
    Widget? trailing,
  }) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width / 3,
              child: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(': $value', style: const TextStyle(fontSize: 18)),
            ),
            if (trailing != null) trailing,
          ],
        ),
        const SizedBox(height: 4),
        Divider(color: Colors.deepPurple[100]),
        const SizedBox(height: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<FavoriteProvider>().count;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 200 - 50),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.deepPurple[50],
                            backgroundImage: _avatarImage(
                              auth.isSignedIn ? auth.profileImagePath : '',
                            ),
                            onBackgroundImageError: (error, stackTrace) {},
                          ),
                        ),
                        if (auth.isSignedIn)
                          IconButton(
                            onPressed: () => _showPicker(context),
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _row(
                  context,
                  Icons.lock,
                  Colors.amber,
                  'Pengguna',
                  auth.isSignedIn ? auth.username : '',
                ),
                _row(
                  context,
                  Icons.person,
                  Colors.blue,
                  'Nama',
                  auth.isSignedIn ? auth.fullName : '',
                  trailing: auth.isSignedIn
                      ? IconButton(
                          onPressed: () => _editFullName(context, auth.fullName),
                          icon: const Icon(Icons.edit),
                        )
                      : null,
                ),
                _row(
                  context,
                  Icons.favorite,
                  Colors.red,
                  'Favorit',
                  '$favoriteCount',
                ),
                const SizedBox(height: 16),
                auth.isSignedIn
                    ? TextButton(
                        onPressed: () {
                          context.read<AuthProvider>().signOut();
                          context.read<FavoriteProvider>().clearAll();
                        },
                        child: const Text('Sign Out'),
                      )
                    : TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/signin');
                        },
                        child: const Text('Sign In'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}