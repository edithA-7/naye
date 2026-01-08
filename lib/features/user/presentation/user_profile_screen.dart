import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:starshot/data/models/user.dart';
import 'package:starshot/features/user/application/user_profile_controller.dart';
import 'package:starshot/features/user/widgets/app_drawer.dart';

class UserProfileScreen extends StatefulWidget {
  final int userId;

  const UserProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final UserProfileController _controller = UserProfileController();

  UserModel? _user;
  bool _loading = true;

  int _totalFotos = 0;
  int _totalLikes = 0;
  int _totalInsignias = 0;

  List<String> _lastPhotosPaths = [];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await _controller.loadProfile(widget.userId);

    if (!mounted) return;
    setState(() {
      _user = data.user;
      _totalFotos = data.totalPhotos;
      _totalLikes = data.totalLikes;
      _totalInsignias = data.totalBadges;
      _lastPhotosPaths = data.lastPhotosPaths;
      _loading = false;
    });
  }

  Future<ImageSource?> _selectAvatarSource() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camara"),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Galeria"),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _requestAvatarPermission(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      return status.isGranted;
    }

    final photos = await Permission.photos.request();
    if (photos.isGranted) return true;

    final storage = await Permission.storage.request();
    return storage.isGranted;
  }

  Future<void> _changeAvatar() async {
    final source = await _selectAvatarSource();
    if (source == null) return;

    final permiso = await _requestAvatarPermission(source);
    if (!permiso) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permiso denegado para acceder a fotos")),
      );
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (picked == null) return;
    if (_user == null) return;

    final updated = UserModel(
      id: _user!.id,
      nombre: _user!.nombre,
      email: _user!.email,
      password: _user!.password,
      cedula: _user!.cedula,
      telefono: _user!.telefono,
      avatarPath: picked.path,
      rol: _user!.rol,
      fechaRegistro: _user!.fechaRegistro,
    );

    await _controller.updateUser(updated);

    if (!mounted) return;
    setState(() => _user = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Foto de perfil actualizada")),
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                "$value",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLastPhotos() {
    if (_lastPhotosPaths.isEmpty) {
      return const Text(
        "Aun no has subido fotos",
        style: TextStyle(color: Colors.grey),
      );
    }

    return Row(
      children: _lastPhotosPaths.map((path) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(path),
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        drawer: AppDrawer(userId: widget.userId),
        appBar: AppBar(
          title: const Text("Mi perfil"),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_user == null) {
      return Scaffold(
        drawer: AppDrawer(userId: widget.userId),
        appBar: AppBar(
          title: const Text("Mi perfil"),
        ),
        body: const Center(
          child: Text("Usuario no encontrado"),
        ),
      );
    }

    final avatarPath = _user!.avatarPath;
    final hasAvatar = avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync();
    final inicial = _user!.nombre.isNotEmpty
        ? _user!.nombre[0].toUpperCase()
        : "?";

    return Scaffold(
      drawer: AppDrawer(userId: widget.userId),
      appBar: AppBar(
        title: const Text("Mi perfil"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _changeAvatar,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.deepPurple,
                    backgroundImage:
                        hasAvatar ? FileImage(File(avatarPath)) : null,
                    child: hasAvatar
                        ? null
                        : Text(
                            inicial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.deepPurple,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _user!.nombre,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _user!.email,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              "Miembro desde: ${_user!.fechaRegistro.split("T").first}",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStatCard("Fotos", _totalFotos, Icons.photo, Colors.blue),
                _buildStatCard("Likes", _totalLikes, Icons.star, Colors.amber),
                _buildStatCard(
                  "Insignias",
                  _totalInsignias,
                  Icons.emoji_events,
                  Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Ultimas fotos subidas",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            _buildLastPhotos(),
          ],
        ),
      ),
    );
  }
}

