import 'dart:io';

import 'package:flutter/material.dart';
import 'package:starshot/data/models/challenge.dart';
import 'package:starshot/data/models/photo.dart';
import 'package:starshot/features/user/application/user_feed_controller.dart';
import 'package:starshot/features/user/presentation/photo_detail_screen.dart';
import 'package:starshot/features/user/widgets/app_drawer.dart';

class UserFeedScreen extends StatefulWidget {
  final int userId;
  const UserFeedScreen({super.key, required this.userId});

  @override
  State<UserFeedScreen> createState() => _UserFeedScreenState();
}

class _UserFeedScreenState extends State<UserFeedScreen> {
  final UserFeedController _controller = UserFeedController();
  bool _loading = true;
  List<Map<String, dynamic>> _feed = [];

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    setState(() => _loading = true);

    final res = await _controller.loadFeed();

    if (!mounted) return;
    setState(() {
      _feed = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(userId: widget.userId),
      appBar: AppBar(
        title: const Text("Feed"),
        actions: [
          IconButton(onPressed: _loadFeed, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _feed.isEmpty
              ? const Center(child: Text("Aun no hay publicaciones"))
              : RefreshIndicator(
                  onRefresh: _loadFeed,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: _feed.length,
                    itemBuilder: (context, i) {
                      final p = _feed[i];

                      final path = (p["ruta_imagen"] ?? "") as String;
                      final userNombre = (p["user_nombre"] ?? "Usuario") as String;
                      final challengeTitulo =
                          (p["challenge_titulo"] ?? "Desafio") as String;
                      final votos = (p["votos"] ?? 0) as int;

                      final photo = Photo(
                        id: p["id"] as int?,
                        challengeId: (p["challenge_id"] ?? 0) as int,
                        userId: (p["user_id"] ?? 0) as int,
                        rutaImagen: path,
                        votos: votos,
                        fechaEnvio: (p["fecha_envio"] ?? "").toString(),
                      );

                      final challenge = Challenge(
                        id: p["challenge_id"] as int?,
                        titulo: challengeTitulo,
                        descripcion: (p["challenge_desc"] ?? "").toString(),
                        fechaInicio: (p["challenge_inicio"] ?? "").toString(),
                        fechaFin: (p["challenge_fin"] ?? "").toString(),
                        imagenPortada:
                            (p["challenge_portada"] ?? "").toString(),
                      );

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  userNombre.isNotEmpty
                                      ? userNombre[0].toUpperCase()
                                      : "?",
                                ),
                              ),
                              title: Text(userNombre),
                              subtitle: Text(challengeTitulo),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text("$votos"),
                                ],
                              ),
                            ),
                            if (path.isNotEmpty && File(path).existsSync())
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PhotoDetailScreen(
                                        photo: photo,
                                        userId: widget.userId,
                                        challenge: challenge,
                                      ),
                                    ),
                                  ).then((_) => _loadFeed());
                                },
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(12),
                                    bottomRight: Radius.circular(12),
                                  ),
                                  child: Image.file(
                                    File(path),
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
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

