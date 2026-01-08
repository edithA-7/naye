import 'dart:io';

import 'package:flutter/material.dart';
import 'package:starshot/features/admin/application/admin_dashboard_controller.dart';

class AdminDashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const AdminDashboardScreen({
    super.key,
    required this.onNavigate,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminDashboardController _controller = AdminDashboardController();
  bool _loading = true;

  int _totalUsers = 0;
  int _totalAdmins = 0;
  int _totalChallenges = 0;
  int _activeChallenges = 0;
  int _totalPhotos = 0;
  int _totalVotes = 0;

  List<Map<String, dynamic>> _topPhotos = [];
  List<Map<String, dynamic>> _lastUsers = [];
  List<Map<String, dynamic>> _challenges = [];
  int? _selectedChallengeId;

  int _roleFilter = 0; // 0=Todos, 1=Admins, 2=Usuarios

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);
    final snapshot = await _controller.load(
      selectedChallengeId: _selectedChallengeId,
    );

    if (!mounted) return;

    setState(() {
      _totalUsers = snapshot.totalUsers;
      _totalAdmins = snapshot.totalAdmins;
      _totalChallenges = snapshot.totalChallenges;
      _activeChallenges = snapshot.activeChallenges;
      _totalPhotos = snapshot.totalPhotos;
      _totalVotes = snapshot.totalVotes;
      _challenges = snapshot.challenges;
      _selectedChallengeId = snapshot.selectedChallengeId;
      _topPhotos = snapshot.topPhotos;
      _lastUsers = snapshot.lastUsers;
      _loading = false;
    });
  }

  Future<void> _loadTopPhotos(int? challengeId) async {
    if (challengeId == null) {
      if (!mounted) return;
      setState(() => _topPhotos = []);
      return;
    }

    final res = await _controller.loadTopPhotos(challengeId);

    if (!mounted) return;
    setState(() => _topPhotos = res);
  }

  void _onChallengeSelected(int? id) {
    if (id == null || id == _selectedChallengeId) return;
    setState(() => _selectedChallengeId = id);
    _loadTopPhotos(id);
  }

  Widget _kpiCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withAlpha(30),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "$value",
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _challengeDropdown() {
    if (_challenges.isEmpty) {
      return const Text("No hay desafios creados.");
    }

    return DropdownButtonFormField<int>(
      initialValue: _selectedChallengeId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: "Selecciona un desafio",
        prefixIcon: Icon(Icons.flag_outlined),
      ),
      items: _challenges.map((c) {
        final id = c["id"] as int;
        final title = (c["titulo"] ?? "Desafio").toString();
        return DropdownMenuItem<int>(
          value: id,
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: _onChallengeSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final kpis = [
      {
        "t": "Usuarios",
        "v": _totalUsers,
        "i": Icons.people_alt_outlined,
        "c": Colors.purple,
        "n": 1,
      },
      {
        "t": "Admins",
        "v": _totalAdmins,
        "i": Icons.admin_panel_settings_outlined,
        "c": Colors.indigo,
        "n": 1,
      },
      {
        "t": "Desafios",
        "v": _totalChallenges,
        "i": Icons.flag_outlined,
        "c": Colors.blue,
        "n": 2,
      },
      {
        "t": "Activos hoy",
        "v": _activeChallenges,
        "i": Icons.bolt_outlined,
        "c": Colors.green,
        "n": 2,
      },
      {
        "t": "Fotos",
        "v": _totalPhotos,
        "i": Icons.photo_library_outlined,
        "c": Colors.orange,
        "n": 3,
      },
      {
        "t": "Likes",
        "v": _totalVotes,
        "i": Icons.star_outline,
        "c": Colors.amber,
        "n": 3,
      },
    ];

    final admins = _lastUsers
        .where((u) => (u["rol"] ?? "user") == "admin")
        .toList();
    final users = _lastUsers
        .where((u) => (u["rol"] ?? "user") != "admin")
        .toList();

    final listToShow = _roleFilter == 1
        ? admins
        : _roleFilter == 2
            ? users
            : _lastUsers;

    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 92,
                      ),
                      itemCount: kpis.length,
                      itemBuilder: (_, i) {
                        final k = kpis[i];
                        return _kpiCard(
                          title: k["t"] as String,
                          value: k["v"] as int,
                          icon: k["i"] as IconData,
                          color: k["c"] as Color,
                          onTap: () => widget.onNavigate(k["n"] as int),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle(
                      Icons.emoji_events_outlined,
                      "Top 3 fotos mas votadas",
                    ),
                    const SizedBox(height: 10),
                    _challengeDropdown(),
                    const SizedBox(height: 10),
                    if (_selectedChallengeId == null)
                      const Text("Selecciona un desafio para ver el top.")
                    else if (_topPhotos.isEmpty)
                      const Text("No hay fotos para este desafio.")
                    else
                      Row(
                        children: _topPhotos.map((p) {
                          final path = (p["ruta_imagen"] ?? "").toString();
                          final votos = _asInt(p["votos"]);
                          return Expanded(
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    height: 120,
                                    child: Image.file(
                                      File(path),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.black12,
                                        child: const Center(
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "$votos votos",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 24),
                    _sectionTitle(
                      Icons.person_outline,
                      "Ultimos usuarios registrados",
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text("Todos"),
                          selected: _roleFilter == 0,
                          onSelected: (_) => setState(() => _roleFilter = 0),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text("Admins"),
                          selected: _roleFilter == 1,
                          onSelected: (_) => setState(() => _roleFilter = 1),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text("Usuarios"),
                          selected: _roleFilter == 2,
                          onSelected: (_) => setState(() => _roleFilter = 2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (listToShow.isEmpty)
                      const Text("No hay usuarios aun.")
                    else
                      Column(
                        children: listToShow.map((u) {
                          final rol = (u["rol"] ?? "user").toString();
                          final nombre = (u["nombre"] ?? "").toString();
                          final email = (u["email"] ?? "").toString();
                          final fecha = (u["fecha_registro"] ?? "").toString();

                          return Card(
                            child: ListTile(
                              leading: Icon(
                                rol == "admin"
                                    ? Icons.admin_panel_settings
                                    : Icons.person,
                              ),
                              title: Text(nombre),
                              subtitle: Text("$email\nRol: $rol"),
                              isThreeLine: true,
                              trailing: Text(
                                fecha.isEmpty ? "" : fecha.split("T").first,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

