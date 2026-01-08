import 'package:flutter/material.dart';

import 'package:starshot/core/config/theme.dart';
import 'package:starshot/data/models/badge.dart' as model;
import 'package:starshot/features/admin/application/admin_badges_controller.dart';

class AdminBadgesScreen extends StatefulWidget {
  const AdminBadgesScreen({super.key});

  @override
  State<AdminBadgesScreen> createState() => _AdminBadgesScreenState();
}

class _AdminBadgesScreenState extends State<AdminBadgesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  final AdminBadgesController _controller = AdminBadgesController();

  bool _loadingBadges = true;
  bool _loadingUsers = true;
  bool _loadingAssigned = false;

  List<model.Badge> _badges = [];
  List<Map<String, dynamic>> _users = [];

  int? _selectedUserId;
  int? _selectedBadgeId;

  List<Map<String, dynamic>> _assigned = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadBadges(), _loadUsers()]);

    if (_users.isNotEmpty && _selectedUserId == null) {
      _selectedUserId = (_users.first["id"] as int);
      await _loadAssigned();
    }
    if (_badges.isNotEmpty && _selectedBadgeId == null) {
      _selectedBadgeId = _badges.first.id;
    }

    if (mounted) setState(() {});
  }

  Future<void> _loadBadges() async {
    setState(() => _loadingBadges = true);
    final data = await _controller.loadBadges();
    if (!mounted) return;
    setState(() {
      _badges = data;
      _loadingBadges = false;
    });
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);

    final res = await _controller.loadUsers();

    if (!mounted) return;
    setState(() {
      _users = res;
      _loadingUsers = false;
    });
  }

  Future<void> _loadAssigned() async {
    if (_selectedUserId == null) return;
    setState(() => _loadingAssigned = true);

    final rows = await _controller.loadAssigned(_selectedUserId!);

    if (!mounted) return;
    setState(() {
      _assigned = rows;
      _loadingAssigned = false;
    });
  }

  String _onlyDate(String s) => s.contains("T") ? s.split("T").first : s;

  Future<void> _openBadgeForm({model.Badge? badge}) async {
    final nombreCtrl = TextEditingController(text: badge?.nombre ?? "");
    final descCtrl = TextEditingController(text: badge?.descripcion ?? "");
    final iconCtrl = TextEditingController(text: badge?.icono ?? "");
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        final bottom = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
          child: Form(
            key: formKey,
            child: ListView(
              shrinkWrap: true,
              children: [
                Text(
                  badge == null ? "Crear insignia" : "Editar insignia",
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: "Nombre"),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Requerido" : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: "Descripción"),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Requerido" : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: iconCtrl,
                  decoration: const InputDecoration(
                    labelText: "Icono (texto o ruta)",
                    hintText: "Ej: assets/badges/primer_paso.png",
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Requerido" : null,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      final b = model.Badge(
                        id: badge?.id,
                        nombre: nombreCtrl.text.trim(),
                        descripcion: descCtrl.text.trim(),
                        icono: iconCtrl.text.trim(),
                      );

                      await _controller.saveBadge(b);

                      if (!mounted) return;
                      Navigator.pop(context, true);
                    },
                    child: const Text("Guardar"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (saved == true) {
      await _loadBadges();
      if (_badges.isNotEmpty && _selectedBadgeId == null) {
        _selectedBadgeId = _badges.first.id;
      }
      if (mounted) setState(() {});
    }
  }

  Future<void> _deleteBadge(model.Badge b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar insignia"),
        content: Text(
          "¿Eliminar '${b.nombre}'? También se quitará a los usuarios.",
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

    await _controller.deleteBadge(b.id!);
    await _loadBadges();
    await _loadAssigned();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Insignia eliminada ✅")));
  }

  Future<void> _assignBadge() async {
    if (_selectedUserId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Selecciona un usuario")));
      return;
    }
    if (_selectedBadgeId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Selecciona una insignia")));
      return;
    }

    final r = await _controller.assignBadge(
      _selectedUserId!,
      _selectedBadgeId!,
    );

    if (!mounted) return;

    if (r == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ese usuario ya tiene esa insignia")),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Insignia asignada ✅")));
    await _loadAssigned();
  }

  Future<void> _removeAssigned(int userBadgeId) async {
    await _controller.removeAssigned(userBadgeId);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Insignia quitada ✅")));
    await _loadAssigned();
  }

  Widget _tabBadgesCrud() {
    if (_loadingBadges) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _loadBadges,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openBadgeForm(),
              icon: const Icon(Icons.add),
              label: const Text("Crear insignia"),
            ),
          ),
          const SizedBox(height: 12),
          if (_badges.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: Center(child: Text("No hay insignias aún")),
            )
          else
            ..._badges.map((b) {
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.emoji_events)),
                  title: Text(b.nombre),
                  subtitle: Text("${b.descripcion}\nIcono: ${b.icono}"),
                  isThreeLine: true,
                  trailing: Wrap(
                    spacing: 6,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openBadgeForm(badge: b),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _deleteBadge(b),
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

  Widget _tabAssignBadges() {
    if (_loadingUsers || _loadingBadges) {
      return const Center(child: CircularProgressIndicator());
    }

    final userLabels = <String>[];
    final userItems = _users.map<DropdownMenuItem<int>>((u) {
      final id = u["id"] as int;
      final nombre = (u["nombre"] ?? "").toString();
      final email = (u["email"] ?? "").toString();
      final rol = (u["rol"] ?? "").toString();
      final label = "$nombre - $email ($rol)";
      userLabels.add(label);
      return DropdownMenuItem<int>(
        value: id,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }).toList();

    final badgeItems = _badges
        .where((b) => b.id != null)
        .map<DropdownMenuItem<int>>((b) {
          return DropdownMenuItem<int>(
            value: b.id!,
            child: Text(
              b.nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        })
        .toList();

    return RefreshIndicator(
      onRefresh: () async {
        await _loadUsers();
        await _loadBadges();
        await _loadAssigned();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            "Asignar insignia a usuario",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: _selectedUserId,
            decoration: const InputDecoration(labelText: "Usuario"),
            items: userItems,
            selectedItemBuilder: (context) {
              return userLabels.map((label) {
                return Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              }).toList();
            },
            onChanged: (v) async {
              setState(() => _selectedUserId = v);
              await _loadAssigned();
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: _selectedBadgeId,
            decoration: const InputDecoration(labelText: "Insignia"),
            items: badgeItems,
            onChanged: (v) => setState(() => _selectedBadgeId = v),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _assignBadge,
              icon: const Icon(Icons.verified),
              label: const Text("Asignar"),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          const Text(
            "Insignias del usuario",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (_selectedUserId == null)
            const Text("Selecciona un usuario arriba.")
          else if (_loadingAssigned)
            const Center(child: CircularProgressIndicator())
          else if (_assigned.isEmpty)
            const Text("Ese usuario todavía no tiene insignias.")
          else
            ..._assigned.map((r) {
              final userBadgeId = r["user_badge_id"] as int;
              final nombre = (r["nombre"] ?? "").toString();
              final desc = (r["descripcion"] ?? "").toString();
              final fecha = (r["fecha_obtenida"] ?? "").toString();

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: StarshotTheme.primary,
                    child: const Icon(Icons.emoji_events, color: Colors.white),
                  ),
                  title: Text(nombre),
                  subtitle: Text("$desc\nObtenida: ${_onlyDate(fecha)}"),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: Colors.redAccent),
                    onPressed: () => _removeAssigned(userBadgeId),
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
        title: const Text("Insignias"),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(icon: Icon(Icons.emoji_events), text: "Gestionar"),
            Tab(icon: Icon(Icons.person_add), text: "Asignar"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_tabBadgesCrud(), _tabAssignBadges()],
      ),
    );
  }
}

