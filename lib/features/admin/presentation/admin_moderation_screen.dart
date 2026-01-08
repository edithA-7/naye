import 'dart:io';

import 'package:flutter/material.dart';
import 'package:starshot/core/config/theme.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/features/admin/application/admin_moderation_controller.dart';

class AdminModerationScreen extends StatefulWidget {
  const AdminModerationScreen({super.key});

  @override
  State<AdminModerationScreen> createState() => _AdminModerationScreenState();
}

class _AdminModerationScreenState extends State<AdminModerationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final AdminModerationController _controller = AdminModerationController();

  bool _loadingPhotos = true;
  bool _loadingComments = true;

  List<Map<String, dynamic>> _photos = [];
  List<Map<String, dynamic>> _comments = [];

  String _qPhotos = "";
  String _qComments = "";

  int? _adminId;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadAdminId();
    _loadAll();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadAdminId() async {
    final session = await SessionManager().getSession();
    _adminId = session?.userId;
  }

  Future<int?> _ensureAdminId() async {
    if (_adminId != null) return _adminId;
    await _loadAdminId();
    return _adminId;
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadPhotos(), _loadComments()]);
  }

  Future<void> _loadPhotos() async {
    setState(() => _loadingPhotos = true);

    final res = await _controller.loadPhotos();

    if (!mounted) return;
    setState(() {
      _photos = res;
      _loadingPhotos = false;
    });
  }

  Future<void> _loadComments() async {
    setState(() => _loadingComments = true);

    final res = await _controller.loadComments();

    if (!mounted) return;
    setState(() {
      _comments = res;
      _loadingComments = false;
    });
  }

  String _onlyDate(String? s) {
    if (s == null) return "";
    return s.contains("T") ? s.split("T").first : s;
  }

  List<Map<String, dynamic>> get _filteredPhotos {
    final q = _qPhotos.trim().toLowerCase();
    if (q.isEmpty) return _photos;

    return _photos.where((p) {
      final user = (p["user_email"] ?? "").toString().toLowerCase();
      final name = (p["user_nombre"] ?? "").toString().toLowerCase();
      final chall = (p["challenge_titulo"] ?? "").toString().toLowerCase();
      final path = (p["ruta_imagen"] ?? "").toString().toLowerCase();
      return user.contains(q) ||
          name.contains(q) ||
          chall.contains(q) ||
          path.contains(q);
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredComments {
    final q = _qComments.trim().toLowerCase();
    if (q.isEmpty) return _comments;

    return _comments.where((c) {
      final user = (c["user_email"] ?? "").toString().toLowerCase();
      final name = (c["user_nombre"] ?? "").toString().toLowerCase();
      final text = (c["texto"] ?? "").toString().toLowerCase();
      return user.contains(q) || name.contains(q) || text.contains(q);
    }).toList();
  }

  Future<void> _confirmDeletePhoto(Map<String, dynamic> p) async {
    final id = p["id"] as int?;
    if (id == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar foto"),
        content: const Text(
          "Se eliminara la foto y tambien sus comentarios y votos relacionados.\nDeseas continuar?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await _controller.deletePhoto(id);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Foto eliminada")));

    await _loadPhotos();
  }

  Future<void> _confirmDeleteComment(Map<String, dynamic> c) async {
    final id = c["id"] as int?;
    if (id == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar comentario"),
        content: const Text("Deseas eliminar este comentario?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await _controller.deleteComment(id);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Comentario eliminado")));

    await _loadComments();
  }

  Future<void> _openCommentsSheet(Map<String, dynamic> p) async {
    final photoId = p["id"] as int?;
    if (photoId == null) return;

    final adminId = await _ensureAdminId();
    if (!mounted) return;
    if (adminId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sesion no encontrada")),
      );
      return;
    }

    final title = (p["challenge_titulo"] ?? "Desafio").toString();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PhotoCommentsSheet(
        controller: _controller,
        photoId: photoId,
        adminId: adminId,
        challengeTitle: title,
      ),
    );
  }

  void _openPhotoPreview(Map<String, dynamic> p) {
    final path = (p["ruta_imagen"] ?? "").toString();

    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                (p["challenge_titulo"] ?? "Desafio").toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: path.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 52,
                            color: Colors.grey.shade600,
                          ),
                        )
                      : Image.file(
                          File(path),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 52,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text("Cerrar"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmDeletePhoto(p);
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text("Eliminar"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photosTab() {
    if (_loadingPhotos) {
      return const Center(child: CircularProgressIndicator());
    }

    final list = _filteredPhotos;

    return RefreshIndicator(
      onRefresh: _loadPhotos,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: "Buscar por usuario / correo / desafio...",
            ),
            onChanged: (v) => setState(() => _qPhotos = v),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(child: Text("No hay fotos para moderar")),
            )
          else
            ...list.map((p) {
              final path = (p["ruta_imagen"] ?? "").toString();
              final user = (p["user_email"] ?? "").toString();
              final chall = (p["challenge_titulo"] ?? "Desafio").toString();
              final fecha = _onlyDate(p["fecha_envio"]?.toString());
              final votos = (p["votos"] ?? 0).toString();

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: path.isEmpty
                          ? Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey.shade600,
                              ),
                            )
                          : Image.file(
                              File(path),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Icon(
                                  Icons.broken_image,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                    ),
                  ),
                  title: Text(
                    chall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text("$user\n$fecha • $votos likes"),
                  isThreeLine: true,
                  onTap: () => _openPhotoPreview(p),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.comment),
                        onPressed: () => _openCommentsSheet(p),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _confirmDeletePhoto(p),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _commentsTab() {
    if (_loadingComments) {
      return const Center(child: CircularProgressIndicator());
    }

    final list = _filteredComments;

    return RefreshIndicator(
      onRefresh: _loadComments,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: "Buscar comentario / usuario / correo...",
            ),
            onChanged: (v) => setState(() => _qComments = v),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(child: Text("No hay comentarios para moderar")),
            )
          else
            ...list.map((c) {
              final user = (c["user_email"] ?? "").toString();
              final text = (c["texto"] ?? "").toString();
              final fecha = _onlyDate(c["fecha"]?.toString());
              final photoId = (c["photo_id"] ?? "").toString();

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: StarshotTheme.primary,
                    child: Icon(Icons.comment, color: Colors.white),
                  ),
                  title: Text(
                    user.isEmpty ? "Usuario" : user,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    "$text\nFoto ID: $photoId • $fecha",
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _confirmDeleteComment(c),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Moderacion"),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(icon: Icon(Icons.photo), text: "Fotos"),
            Tab(icon: Icon(Icons.comment), text: "Comentarios"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_photosTab(), _commentsTab()],
      ),
    );
  }
}

class _PhotoCommentsSheet extends StatefulWidget {
  final AdminModerationController controller;
  final int photoId;
  final int adminId;
  final String challengeTitle;

  const _PhotoCommentsSheet({
    required this.controller,
    required this.photoId,
    required this.adminId,
    required this.challengeTitle,
  });

  @override
  State<_PhotoCommentsSheet> createState() => _PhotoCommentsSheetState();
}

class _PhotoCommentsSheetState extends State<_PhotoCommentsSheet> {
  final TextEditingController _ctrl = TextEditingController();

  bool _loading = true;
  List<Map<String, dynamic>> _comments = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  String _onlyDate(String? s) {
    if (s == null) return "";
    return s.contains("T") ? s.split("T").first : s;
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final res = await widget.controller.loadPhotoComments(widget.photoId);

    if (!mounted) return;
    setState(() {
      _comments = res;
      _loading = false;
    });
  }

  Future<void> _addComment() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    await widget.controller.addComment(
      photoId: widget.photoId,
      userId: widget.adminId,
      text: text,
    );

    if (!mounted) return;
    _ctrl.clear();
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Comentario publicado")),
    );
  }

  Future<void> _deleteComment(int id) async {
    if (id <= 0) return;
    await widget.controller.deleteComment(id);
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.75;

    return SafeArea(
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Row(
                children: [
                  const Icon(Icons.comment),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "Comentarios",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      widget.challengeTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _comments.isEmpty
                      ? const Center(child: Text("No hay comentarios aun"))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _comments.length,
                          itemBuilder: (_, i) {
                            final c = _comments[i];
                            final name =
                                (c["user_nombre"] ?? "Usuario").toString();
                            final initial =
                                name.isNotEmpty ? name[0].toUpperCase() : "?";
                            final text = (c["texto"] ?? "").toString();
                            final date = _onlyDate(c["fecha"]?.toString());
                            final userId = _asInt(c["user_id"]);
                            final isMine = userId == widget.adminId;

                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(child: Text(initial)),
                                title: Text(isMine ? "$name (tu)" : name),
                                subtitle: Text("$text\n$date"),
                                isThreeLine: true,
                                trailing: isMine
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () =>
                                            _deleteComment(_asInt(c["id"])),
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                8,
                12,
                12 + MediaQuery.of(context).viewInsets.bottom,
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
          ],
        ),
      ),
    );
  }
}

