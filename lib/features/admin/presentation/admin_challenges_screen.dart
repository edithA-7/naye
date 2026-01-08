import 'package:flutter/material.dart';
import 'package:starshot/data/models/challenge.dart';
import 'package:starshot/features/admin/application/admin_challenges_controller.dart';

class AdminChallengesScreen extends StatefulWidget {
  const AdminChallengesScreen({super.key});

  @override
  State<AdminChallengesScreen> createState() => _AdminChallengesScreenState();
}

class _AdminChallengesScreenState extends State<AdminChallengesScreen> {
  final AdminChallengesController _controller = AdminChallengesController();

  bool _loading = true;
  List<Challenge> _challenges = [];

  @override
  void initState() {
    super.initState();
    _loadChallenges();
  }

  Future<void> _loadChallenges() async {
    setState(() => _loading = true);
    final data = await _controller.loadChallenges();
    if (!mounted) return;
    setState(() {
      _challenges = data;
      _loading = false;
    });
  }

  Future<void> _openChallengeForm({Challenge? challenge}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ChallengeForm(
        controller: _controller,
        challenge: challenge,
      ),
    );

    if (saved == true) {
      await _loadChallenges();
    }
  }

  Future<void> _deleteChallenge(Challenge c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar desafío"),
        content: Text("¿Seguro que deseas eliminar “${c.titulo}”?"),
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

    await _controller.deleteChallenge(c.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Desafío eliminado")));

    await _loadChallenges();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestionar desafíos"),
        actions: [
          IconButton(
            onPressed: _loadChallenges,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openChallengeForm(),
        icon: const Icon(Icons.add),
        label: const Text("Nuevo"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _challenges.isEmpty
          ? const Center(child: Text("No hay desafíos todavía"))
          : RefreshIndicator(
              onRefresh: _loadChallenges,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: _challenges.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final c = _challenges[i];
                  final ini = c.fechaInicio.split("T").first;
                  final fin = c.fechaFin.split("T").first;

                  return Card(
                    child: ListTile(
                      title: Text(c.titulo),
                      subtitle: Text(
                        "${(c.descripcion ?? "").trim().isEmpty ? "Sin descripción" : c.descripcion}\nDel $ini al $fin",
                      ),
                      isThreeLine: true,
                      trailing: Wrap(
                        spacing: 6,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _openChallengeForm(challenge: c),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteChallenge(c),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _ChallengeForm extends StatefulWidget {
  final AdminChallengesController controller;
  final Challenge? challenge;

  const _ChallengeForm({required this.controller, this.challenge});

  @override
  State<_ChallengeForm> createState() => _ChallengeFormState();
}

class _ChallengeFormState extends State<_ChallengeForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _tituloCtrl;
  late TextEditingController _descripcionCtrl;

  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.challenge;

    _tituloCtrl = TextEditingController(text: c?.titulo ?? "");
    _descripcionCtrl = TextEditingController(text: c?.descripcion ?? "");

    _fechaInicio = c == null ? null : DateTime.tryParse(c.fechaInicio);
    _fechaFin = c == null ? null : DateTime.tryParse(c.fechaFin);
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime? d) {
    if (d == null) return "Seleccionar fecha";
    return "${d.day}/${d.month}/${d.year}";
  }

  Future<void> _pickInicio() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) setState(() => _fechaInicio = picked);
  }

  Future<void> _pickFin() async {
    final base = _fechaInicio ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin ?? base,
      firstDate: base,
      lastDate: DateTime(base.year + 3),
    );
    if (picked != null) setState(() => _fechaFin = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fechaInicio == null || _fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona fecha inicio y fin")),
      );
      return;
    }

    if (_fechaFin!.isBefore(_fechaInicio!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("La fecha fin no puede ser antes de inicio"),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final c = Challenge(
      id: widget.challenge?.id,
      titulo: _tituloCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim().isEmpty
          ? null
          : _descripcionCtrl.text.trim(),
      fechaInicio: _fechaInicio!.toIso8601String(),
      fechaFin: _fechaFin!.toIso8601String(),
      imagenPortada: widget.challenge?.imagenPortada,
    );

    await widget.controller.saveChallenge(c);

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              widget.challenge == null ? "Nuevo desafío" : "Editar desafío",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(labelText: "Título"),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? "Campo requerido" : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: "Descripción (opcional)",
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : _pickInicio,
                    child: Text("Inicio: ${_fmt(_fechaInicio)}"),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : _pickFin,
                    child: Text("Fin: ${_fmt(_fechaFin)}"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            _saving
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _save,
                      child: const Text("Guardar"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

