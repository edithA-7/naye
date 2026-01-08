import 'package:flutter/material.dart';
import 'package:starshot/data/models/user.dart';
import 'package:starshot/core/utils/validators.dart';
import 'package:starshot/features/admin/application/admin_users_controller.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final AdminUsersController _controller = AdminUsersController();
  bool _loading = true;
  List<UserModel> _users = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _controller.loadUsers();
    setState(() {
      _users = data;
      _loading = false;
    });
  }

  Future<void> _openForm({UserModel? user}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _UserForm(user: user),
    );

    if (result == true) {
      await _load();
    }
  }

  Future<void> _delete(UserModel u) async {
    if (u.rol == 'admin') {
      final count = await _controller.countAdmins();
      if (count <= 1) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No puedes eliminar el ultimo admin"),
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar usuario"),
        content: Text("¿Seguro que deseas eliminar a ${u.nombre}?"),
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
    await _controller.deleteUser(u.id!);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final u = _users[i];
          final isAdmin = u.rol == 'admin';

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.person,
                ),
              ),
              title: Text(u.nombre),
              subtitle: Text("${u.email}\nRol: ${u.rol}"),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 6,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _openForm(user: u),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _delete(u),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _UserForm extends StatefulWidget {
  final UserModel? user;
  const _UserForm({this.user});

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  final AdminUsersController _controller = AdminUsersController();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nombre;
  late TextEditingController email;
  late TextEditingController cedula;
  late TextEditingController telefono;
  late TextEditingController password;

  String rol = 'user';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    nombre = TextEditingController(text: u?.nombre ?? "");
    email = TextEditingController(text: u?.email ?? "");
    cedula = TextEditingController(text: u?.cedula ?? "");
    telefono = TextEditingController(text: u?.telefono ?? "");
    password = TextEditingController(text: u?.password ?? "");
    rol = u?.rol ?? 'user';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    // evitar emails duplicados cuando creas/actualizas
    final existing = await _controller.getUserByEmail(email.text.trim());
    if (existing != null && existing.id != widget.user?.id) {
      setState(() => _saving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Ese correo ya existe")));
      return;
    }

    final u = UserModel(
      id: widget.user?.id,
      nombre: nombre.text.trim(),
      email: email.text.trim(),
      password: password.text.trim(),
      cedula: cedula.text.trim(),
      telefono: telefono.text.trim(),
      avatarPath: widget.user?.avatarPath,
      rol: rol,
      fechaRegistro:
          widget.user?.fechaRegistro ?? DateTime.now().toIso8601String(),
    );

    await _controller.saveUser(u);

    setState(() => _saving = false);
    if (!mounted) return;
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
              widget.user == null ? "Crear usuario" : "Editar usuario",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: nombre,
              decoration: const InputDecoration(labelText: "Nombre"),
              validator: Validators.requiredField,
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: email,
              decoration: const InputDecoration(labelText: "Correo"),
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: cedula,
              decoration: const InputDecoration(labelText: "Cédula"),
              keyboardType: TextInputType.number,
              validator: Validators.cedula10,
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: telefono,
              decoration: const InputDecoration(labelText: "Teléfono"),
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: password,
              decoration: const InputDecoration(labelText: "Contraseña"),
              obscureText: true,
              validator: Validators.passwordStrong,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: rol,
              decoration: const InputDecoration(labelText: "Rol"),
              items: const [
                DropdownMenuItem(value: 'user', child: Text("user")),
                DropdownMenuItem(value: 'admin', child: Text("admin")),
              ],
              onChanged: (v) => setState(() => rol = v ?? 'user'),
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

