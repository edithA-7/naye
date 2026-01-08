import 'package:flutter/material.dart';
import 'package:starshot/data/models/challenge.dart';
import 'package:starshot/features/user/application/user_challenges_controller.dart';
import 'package:starshot/features/user/presentation/user_challenge_detail_screen.dart';
import 'package:starshot/features/user/presentation/user_gallery_screen.dart';
import 'package:starshot/features/user/presentation/user_profile_screen.dart';
import 'package:starshot/features/user/widgets/app_drawer.dart';

// ✅ CORRECCIÓN 1: El nombre debe ser UserHomeScreen
class UserHomeScreen extends StatefulWidget {
  final int userId;
  const UserHomeScreen({super.key, required this.userId});
  
  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _index = 0;

  // ✅ CORRECCIÓN 2: Declaramos aquí, inicializamos en initState
  late final List<Widget> _pages;
  final _titles = const ["Desafíos", "Mi galería", "Mi perfil"];

  @override
  void initState() {
    super.initState();
    // ✅ CORRECCIÓN 3: Inicialización segura
    _pages = [
      _ChallengesTab(userId: widget.userId),
      UserGalleryScreen(userId: widget.userId),
      UserProfileScreen(userId: widget.userId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(userId: widget.userId),
      appBar: AppBar(title: Text(_titles[_index]), centerTitle: true),
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Desafíos"),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library),
            label: "Galería",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}

/// -------------------------------
/// TAB: DESAFÍOS (Optimizado)
/// -------------------------------
enum ChallengeFilter { disponibles, proximos, vencidos }

class _ChallengesTab extends StatefulWidget {
  final int userId;
  const _ChallengesTab({required this.userId});

  @override
  State<_ChallengesTab> createState() => _ChallengesTabState();
}

class _ChallengesTabState extends State<_ChallengesTab> {
  final UserChallengesController _controller = UserChallengesController();

  bool _loading = true;
  List<Challenge> _all = [];
  ChallengeFilter _filter = ChallengeFilter.disponibles;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await _controller.loadChallenges();
    if (!mounted) return;
    setState(() {
      _all = data;
      _loading = false;
    });
  }

  // --- Utilidades de Fecha ---
  DateTime _parse(String iso) {
    return DateTime.tryParse(iso) ?? DateTime(2000);
  }

  String _formatDate(String iso) {
    final d = _parse(iso);
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }

  // --- Lógica de Filtros ---
  bool _isDisponible(Challenge c, DateTime now) {
    final ini = _parse(c.fechaInicio);
    final fin = _parse(c.fechaFin);
    return (now.isAtSameMomentAs(ini) || now.isAfter(ini)) &&
        (now.isAtSameMomentAs(fin) || now.isBefore(fin));
  }

  bool _isProximo(Challenge c, DateTime now) {
    final ini = _parse(c.fechaInicio);
    return now.isBefore(ini);
  }

  bool _isVencido(Challenge c, DateTime now) {
    final fin = _parse(c.fechaFin);
    return now.isAfter(fin);
  }

  List<Challenge> _filtered() {
    final now = DateTime.now();

    final list = _all.where((c) {
      if (_filter == ChallengeFilter.disponibles) return _isDisponible(c, now);
      if (_filter == ChallengeFilter.proximos) return _isProximo(c, now);
      return _isVencido(c, now);
    }).toList();

    list.sort((a, b) {
      final aIni = _parse(a.fechaInicio);
      final bIni = _parse(b.fechaInicio);
      final aFin = _parse(a.fechaFin);
      final bFin = _parse(b.fechaFin);

      if (_filter == ChallengeFilter.disponibles) return aFin.compareTo(bFin);
      if (_filter == ChallengeFilter.proximos) return aIni.compareTo(bIni);
      return bFin.compareTo(aFin);
    });

    return list;
  }

  Widget _filterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _buildChip("Disponibles", ChallengeFilter.disponibles),
          _buildChip("Próximos", ChallengeFilter.proximos),
          _buildChip("Vencidos", ChallengeFilter.vencidos),
        ],
      ),
    );
  }

  Widget _buildChip(String label, ChallengeFilter f) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == f,
      onSelected: (_) => setState(() => _filter = f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered();

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // 1. Filtros fijos arriba
        _filterChips(),

        // 2. Lista optimizada con Builder
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.2,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          _getEmptyMessage(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 12,
                      right: 12,
                      bottom: 20,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final c = items[index];
                      final subtitle =
                          "Del ${_formatDate(c.fechaInicio)} al ${_formatDate(c.fechaFin)}";

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            c.titulo,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(subtitle),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UserChallengeDetailScreen(
                                  challenge: c,
                                  userId: widget.userId,
                                ),
                              ),
                            ).then((_) => _load());
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  String _getEmptyMessage() {
    switch (_filter) {
      case ChallengeFilter.disponibles:
        return "No hay desafíos disponibles por ahora.";
      case ChallengeFilter.proximos:
        return "No hay desafíos próximos.";
      case ChallengeFilter.vencidos:
        return "No hay desafíos vencidos.";
    }
  }
}

