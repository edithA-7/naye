import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:starshot/data/models/challenge.dart';
import 'package:starshot/data/models/photo.dart';
import 'package:starshot/features/user/application/user_challenge_detail_controller.dart';
import 'package:starshot/features/user/presentation/photo_detail_screen.dart';

class UserChallengeDetailScreen extends StatefulWidget {
  final Challenge challenge;
  final int userId;

  const UserChallengeDetailScreen({
    super.key,
    required this.challenge,
    required this.userId,
  });

  @override
  State<UserChallengeDetailScreen> createState() =>
      _UserChallengeDetailScreenState();
}

class _UserChallengeDetailScreenState extends State<UserChallengeDetailScreen> {
  final UserChallengeDetailController _controller =
      UserChallengeDetailController();

  List<ChallengePost> _posts = [];
  Set<int> _votedPhotoIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    setState(() => _loading = true);

    final challengeId = widget.challenge.id;
    if (challengeId == null) {
      if (!mounted) return;
      setState(() {
        _posts = [];
        _votedPhotoIds = {};
        _loading = false;
      });
      return;
    }

    final data = await _controller.loadChallenge(
      challengeId,
      widget.userId,
    );

    if (!mounted) return;
    setState(() {
      _posts = data.posts;
      _votedPhotoIds = data.votedPhotoIds;
      _loading = false;
    });
  }

  Future<ImageSource?> _selectSource() async {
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

  Future<bool> _requestPermission(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      return status.isGranted;
    }

    final photos = await Permission.photos.request();
    if (photos.isGranted) return true;

    final storage = await Permission.storage.request();
    return storage.isGranted;
  }

  Future<void> _addPhoto() async {
    final challengeId = widget.challenge.id;
    if (challengeId == null) return;

    final count = await _controller.countUserPhotosForChallenge(
      widget.userId,
      challengeId,
    );

    if (!mounted) return;
    if (count >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maximo 5 fotos por desafio.")),
      );
      return;
    }

    final source = await _selectSource();
    if (source == null) return;

    final permiso = await _requestPermission(source);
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

    final newPhoto = Photo(
      challengeId: challengeId,
      userId: widget.userId,
      rutaImagen: picked.path,
      votos: 0,
      fechaEnvio: DateTime.now().toIso8601String(),
    );

    await _controller.addPhoto(newPhoto);
    await _loadPhotos();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Foto subida con exito")),
    );
  }

  Future<void> _toggleLike(int index) async {
    final post = _posts[index];
    final p = post.photo;
    if (p.id == null) return;

    final alreadyVoted = _votedPhotoIds.contains(p.id);
    if (!alreadyVoted) {
      await _controller.addVote(widget.userId, p.id!);

      final updated = Photo(
        id: p.id,
        challengeId: p.challengeId,
        userId: p.userId,
        rutaImagen: p.rutaImagen,
        votos: p.votos + 1,
        fechaEnvio: p.fechaEnvio,
      );

      await _controller.updatePhoto(updated);

      if (!mounted) return;
      setState(() {
        _posts[index] = post.copyWith(photo: updated);
        _votedPhotoIds.add(p.id!);
      });
    } else {
      await _controller.removeVote(widget.userId, p.id!);

      final newVotes = (p.votos - 1) < 0 ? 0 : p.votos - 1;
      final updated = Photo(
        id: p.id,
        challengeId: p.challengeId,
        userId: p.userId,
        rutaImagen: p.rutaImagen,
        votos: newVotes,
        fechaEnvio: p.fechaEnvio,
      );

      await _controller.updatePhoto(updated);

      if (!mounted) return;
      setState(() {
        _posts[index] = post.copyWith(photo: updated);
        _votedPhotoIds.remove(p.id!);
      });
    }
  }

  String _dateOnly(String iso) {
    if (iso.isEmpty) return "";
    if (iso.contains("T")) return iso.split("T").first;
    if (iso.contains(" ")) return iso.split(" ").first;
    return iso;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.challenge.titulo)),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPhoto,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _posts.isEmpty
              ? const Center(child: Text("Aun no hay fotos en este desafio"))
              : RefreshIndicator(
                  onRefresh: _loadPhotos,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 24, top: 8),
                    itemCount: _posts.length,
                    itemBuilder: (context, index) {
                      final post = _posts[index];
                      final p = post.photo;
                      final liked = p.id != null && _votedPhotoIds.contains(p.id);
                      final userName = post.userName;
                      final initial = userName.isNotEmpty
                          ? userName[0].toUpperCase()
                          : "?";

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: CircleAvatar(child: Text(initial)),
                              title: Text(userName),
                              subtitle: Text(_dateOnly(p.fechaEnvio)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text("${p.votos}"),
                                ],
                              ),
                            ),
                            if (p.rutaImagen.isNotEmpty &&
                                File(p.rutaImagen).existsSync())
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PhotoDetailScreen(
                                        photo: p,
                                        userId: widget.userId,
                                        challenge: widget.challenge,
                                      ),
                                    ),
                                  ).then((_) => _loadPhotos());
                                },
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(12),
                                    bottomRight: Radius.circular(12),
                                  ),
                                  child: Image.file(
                                    File(p.rutaImagen),
                                    width: double.infinity,
                                    height: 320,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            else
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  "Imagen no encontrada en el dispositivo.",
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      liked ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                    ),
                                    onPressed: () => _toggleLike(index),
                                  ),
                                  Text("${p.votos} likes"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

