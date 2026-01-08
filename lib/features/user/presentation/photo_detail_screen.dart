import 'dart:io';
import 'package:flutter/material.dart';

import 'package:starshot/data/models/photo.dart';
import 'package:starshot/data/models/challenge.dart';
import 'package:starshot/data/models/comment.dart';
import 'package:starshot/data/models/user.dart';
import 'package:starshot/features/user/application/photo_detail_controller.dart';

class PhotoDetailScreen extends StatefulWidget {
  final Photo photo;
  final int userId;
  final Challenge challenge;

  const PhotoDetailScreen({
    super.key,
    required this.photo,
    required this.userId,
    required this.challenge,
  });

  @override
  State<PhotoDetailScreen> createState() => _PhotoDetailScreenState();
}

class _PhotoDetailScreenState extends State<PhotoDetailScreen> {
  final PhotoDetailController _controller = PhotoDetailController();

  final TextEditingController _ctrl = TextEditingController();

  late Photo _photo;
  bool _liked = false;

  List<CommentModel> _comments = [];
  bool _loadingComments = true;

  UserModel? _owner;
  final Map<int, UserModel> _userCache = {};

  @override
  void initState() {
    super.initState();
    _photo = widget.photo;
    _init();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await _loadOwner();
    await _loadLiked();
    await _loadComments();
  }

  void _goBack() {
    // Devolvemos la foto actualizada (con los nuevos votos)
    Navigator.pop(context, _photo);
  }

  Future<void> _loadOwner() async {
    try {
      final u = await _controller.loadUser(_photo.userId);
      if (!mounted) return;
      setState(() => _owner = u);
      if (u != null && u.id != null) _userCache[u.id!] = u;
    } catch (_) {}
  }

  Future<void> _loadLiked() async {
    if (_photo.id == null) return;
    try {
      final voted = await _controller.loadVotedPhotoIds(widget.userId);
      if (!mounted) return;
      setState(() => _liked = voted.contains(_photo.id));
    } catch (_) {}
  }

  Future<void> _loadComments() async {
    setState(() => _loadingComments = true);

    final list = await _controller.loadComments(_photo.id!);

    for (final c in list) {
      if (!_userCache.containsKey(c.userId)) {
        try {
          final u = await _controller.loadUser(c.userId);
          if (u != null && u.id != null) _userCache[u.id!] = u;
        } catch (_) {}
      }
    }

    if (!mounted) return;
    setState(() {
      _comments = list;
      _loadingComments = false;
    });
  }

  Future<void> _addComment() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    await _controller.addComment(
      photoId: _photo.id!,
      userId: widget.userId,
      text: text,
    );

    // CORRECCIÓN 1: Verificar 'mounted' antes de usar 'context' tras un await
    if (!mounted) return;

    _ctrl.clear();
    FocusScope.of(context).unfocus();
    await _loadComments();
  }

  Future<void> _toggleLike() async {
    if (_photo.id == null) return;

    final photoId = _photo.id!;
    final currentlyLiked = _liked;

    if (!currentlyLiked) {
      await _controller.addVote(widget.userId, photoId);

      final updated = Photo(
        id: _photo.id,
        challengeId: _photo.challengeId,
        userId: _photo.userId,
        rutaImagen: _photo.rutaImagen,
        votos: _photo.votos + 1,
        fechaEnvio: _photo.fechaEnvio,
      );

      await _controller.updatePhoto(updated);

      if (!mounted) return;
      setState(() {
        _photo = updated;
        _liked = true;
      });
    } else {
      await _controller.removeVote(widget.userId, photoId);

      final newVotes = (_photo.votos - 1) < 0 ? 0 : _photo.votos - 1;

      final updated = Photo(
        id: _photo.id,
        challengeId: _photo.challengeId,
        userId: _photo.userId,
        rutaImagen: _photo.rutaImagen,
        votos: newVotes,
        fechaEnvio: _photo.fechaEnvio,
      );

      await _controller.updatePhoto(updated);

      if (!mounted) return;
      setState(() {
        _photo = updated;
        _liked = false;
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
    final ownerName = _owner?.nombre ?? "Usuario";
    final ownerInitial = ownerName.isNotEmpty
        ? ownerName[0].toUpperCase()
        : "?";

    // CORRECCIÓN 2: Reemplazo de WillPopScope por PopScope
    return PopScope(
      canPop: false, // Bloqueamos el "Atrás" automático
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _goBack(); // Ejecutamos nuestra lógica manual
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Foto"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _goBack,
          ),
        ),
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.file(
                      File(_photo.rutaImagen),
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: _LikeChip(
                      liked: _liked,
                      count: _photo.votos,
                      onTap: _toggleLike,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  CircleAvatar(radius: 18, child: Text(ownerInitial)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ownerName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          "Desafío: ${widget.challenge.titulo}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _dateOnly(_photo.fechaEnvio),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: InkWell(
                onTap: _toggleLike,
                child: Row(
                  children: [
                    Icon(
                      _liked ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 6),
                    Text("${_photo.votos} likes"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _loadingComments
                  ? const Center(child: CircularProgressIndicator())
                  : _comments.isEmpty
                  ? const Center(child: Text("Sé el primero en comentar ✨"))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: _comments.length,
                      itemBuilder: (_, i) {
                        final c = _comments[i];
                        final u = _userCache[c.userId];
                        final name = u?.nombre ?? "Usuario";
                        final initial = name.isNotEmpty
                            ? name[0].toUpperCase()
                            : "?";

                        return ListTile(
                          leading: CircleAvatar(
                            radius: 16,
                            child: Text(initial),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _dateOnly(c.fecha),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(c.texto),
                        );
                      },
                    ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              top: 8,
              bottom: 12 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _addComment(),
                    decoration: const InputDecoration(
                      hintText: "Escribe un comentario...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addComment,
                  child: const Text("Enviar"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LikeChip extends StatelessWidget {
  final bool liked;
  final int count;
  final VoidCallback onTap;

  const _LikeChip({
    required this.liked,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      // CORRECCIÓN 3: Reemplazo de withOpacity por withValues
      color: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                liked ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                "$count",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

