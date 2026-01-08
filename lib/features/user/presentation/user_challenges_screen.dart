import 'package:flutter/material.dart';
import 'package:starshot/data/models/challenge.dart';
import 'package:starshot/features/user/application/user_challenges_controller.dart';
import 'package:starshot/features/user/presentation/user_challenge_detail_screen.dart';
import 'package:starshot/features/user/widgets/app_drawer.dart';

enum ChallengeFilter { disponibles, proximos, vencidos }

class UserChallengesScreen extends StatefulWidget {
  final int userId;

  const UserChallengesScreen({super.key, required this.userId});

  @override
  State<UserChallengesScreen> createState() => _UserChallengesScreenState();
}

class _UserChallengesScreenState extends State<UserChallengesScreen> {
  final UserChallengesController _controller = UserChallengesController();
  List<Challenge> _all = [];
  bool _loading = true;
  ChallengeFilter _filter = ChallengeFilter.disponibles;

  @override
  void initState() {
    super.initState();
    _loadChallenges();
  }

  Future<void> _loadChallenges() async {
    try {
      final data = await _controller.loadChallenges();
      if (!mounted) return;
      setState(() {
        _all = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error cargando desafios")),
      );
    }
  }

  DateTime _parse(String iso) {
    return DateTime.tryParse(iso) ?? DateTime(2000);
  }

  String _formatDate(String iso) {
    final d = _parse(iso);
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }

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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _buildChip("Disponibles", ChallengeFilter.disponibles),
          _buildChip("Proximos", ChallengeFilter.proximos),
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

  String _emptyMessage() {
    switch (_filter) {
      case ChallengeFilter.disponibles:
        return "No hay desafios disponibles por ahora.";
      case ChallengeFilter.proximos:
        return "No hay desafios proximos.";
      case ChallengeFilter.vencidos:
        return "No hay desafios vencidos.";
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered();

    return Scaffold(
      drawer: AppDrawer(userId: widget.userId),
      appBar: AppBar(title: const Text("Desafios")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadChallenges,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                children: [
                  _filterChips(),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        _emptyMessage(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ...items.map((c) {
                      final inicio = _formatDate(c.fechaInicio);
                      final fin = _formatDate(c.fechaFin);
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        child: ListTile(
                          title: Text(c.titulo),
                          subtitle: Text(
                            "${c.descripcion ?? ""}\nDel $inicio al $fin",
                          ),
                          isThreeLine: true,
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
                            );
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

