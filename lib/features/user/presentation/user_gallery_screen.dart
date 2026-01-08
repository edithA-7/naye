import 'dart:io';

import 'package:flutter/material.dart';
import 'package:starshot/data/models/photo.dart';
import 'package:starshot/features/user/application/user_gallery_controller.dart';
import 'package:starshot/features/user/widgets/app_drawer.dart';

class UserGalleryScreen extends StatefulWidget {
  final int userId;

  const UserGalleryScreen({
    super.key,
    required this.userId,
  });

  @override
  State<UserGalleryScreen> createState() => _UserGalleryScreenState();
}

class _UserGalleryScreenState extends State<UserGalleryScreen> {
  final UserGalleryController _controller = UserGalleryController();
  bool _loading = true;
  List<Photo> _photos = [];

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    setState(() => _loading = true);
    final photos = await _controller.loadPhotos(widget.userId);
    if (!mounted) return;
    setState(() {
      _photos = photos;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(userId: widget.userId),
      appBar: AppBar(
        title: const Text("Mi galería"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _photos.isEmpty
              ? const Center(child: Text("Todavía no has subido fotos 📸"))
              : RefreshIndicator(
                  onRefresh: _loadPhotos,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(10),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: _photos.length,
                    itemBuilder: (context, index) {
                      final p = _photos[index];
                      return GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => Dialog(
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Image.file(
                                  File(p.rutaImagen),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(p.rutaImagen),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

