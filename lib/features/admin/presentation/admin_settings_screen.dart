import 'package:flutter/material.dart';
import 'package:starshot/core/config/theme.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/core/utils/validators.dart';
import 'package:starshot/data/models/user.dart';
import 'package:starshot/features/admin/application/admin_settings_controller.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final AdminSettingsController _controller = AdminSettingsController();

  bool _loading = true;
  UserModel? _me;

  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _savingPass = false;

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMe() async {
    setState(() => _loading = true);

    final u = await _controller.loadCurrentAdmin();

    if (u == null) {
      if (!mounted) return;
      setState(() {
        _me = null;
        _loading = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _me = u;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Cerrar sesion"),
        content: const Text("Seguro que deseas cerrar sesion?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await SessionManager().clearSession();

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/login", (_) => false);
  }

  Future<void> _changePassword() async {
    if (_me == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo cargar tu usuario")),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_oldCtrl.text.trim() != _me!.password) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("La contrasena actual no coincide")),
      );
      return;
    }

    if (_newCtrl.text.trim() != _confirmCtrl.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("La confirmacion no coincide")),
      );
      return;
    }

    setState(() => _savingPass = true);

    final updated = await _controller.updatePassword(
      _me!,
      _newCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() {
      _me = updated;
      _savingPass = false;
      _oldCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Contrasena actualizada")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Configuracion (Admin)")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMe,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: StarshotTheme.primary,
                        child: const Icon(
                          Icons.admin_panel_settings,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(_me?.nombre ?? "Admin"),
                      subtitle: Text(
                        "${_me?.email ?? ""}\nRol: ${_me?.rol ?? ""}",
                      ),
                      isThreeLine: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Seguridad",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _oldCtrl,
                              obscureText: _obscureOld,
                              decoration: InputDecoration(
                                labelText: "Contrasena actual",
                                prefixIcon: const Icon(Icons.lock),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureOld
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureOld = !_obscureOld,
                                  ),
                                ),
                              ),
                              validator: Validators.requiredField,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _newCtrl,
                              obscureText: _obscureNew,
                              decoration: InputDecoration(
                                labelText: "Nueva contrasena",
                                prefixIcon: const Icon(Icons.lock_reset),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureNew
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureNew = !_obscureNew,
                                  ),
                                ),
                              ),
                              validator: Validators.passwordStrong,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _confirmCtrl,
                              obscureText: _obscureConfirm,
                              decoration: InputDecoration(
                                labelText: "Confirmar nueva contrasena",
                                prefixIcon: const Icon(Icons.verified),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                ),
                              ),
                              validator: Validators.requiredField,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: _savingPass
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : ElevatedButton(
                                      onPressed: _changePassword,
                                      child: const Text("Guardar contrasena"),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text("Cerrar sesion"),
                      onTap: _logout,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

