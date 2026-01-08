import 'package:flutter/material.dart';
import 'package:starshot/features/admin/application/admin_reports_controller.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final AdminReportsController _controller = AdminReportsController();
  bool _loading = true;

  List<Map<String, dynamic>> _challengeStats = [];
  List<Map<String, dynamic>> _topUsers = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final data = await _controller.loadReports();

    setState(() {
      _challengeStats = data.challengeStats;
      _topUsers = data.topUsers;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reportes"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReports,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Desafíos – Resumen",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    if (_challengeStats.isEmpty)
                      const Text("No hay desafíos aún.")
                    else
                      Column(
                        children: _challengeStats.map((c) {
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.flag),
                              title: Text(c["titulo"] as String),
                              subtitle: Text(
                                "Fotos: ${c["total_fotos"]}   •   Likes: ${c["total_votos"]}",
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      "Top 5 usuarios por likes",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    if (_topUsers.isEmpty)
                      const Text("No hay usuarios con actividad.")
                    else
                      Column(
                        children: _topUsers.map((u) {
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.person),
                              title: Text(u["nombre"] as String),
                              subtitle: Text(
                                "${u["email"]}\nFotos: ${u["total_fotos"]}  •  Likes: ${u["total_likes"]}",
                              ),
                              isThreeLine: true,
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

