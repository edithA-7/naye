import 'package:flutter/material.dart';
import 'package:starshot/data/models/user.dart';
import 'package:starshot/features/auth/application/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombreCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final cedulaCtrl = TextEditingController();
  final telefonoCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  final AuthController _authController = AuthController();

  bool _loading = false;

  // ✅ Ojito
  bool _obscure = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final newUser = UserModel(
      nombre: nombreCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      password: passCtrl.text.trim(),
      cedula: cedulaCtrl.text.trim(),
      telefono: telefonoCtrl.text.trim(),
      rol: "user",
      fechaRegistro: DateTime.now().toIso8601String(),
    );

    try {
      final id = await _authController.register(newUser);
      setState(() => _loading = false);

      if (!mounted) return;

      if (id > 0) {
        // Correo de bienvenida (si falla, no rompe la app)
        _authController.sendWelcomeEmail(newUser);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cuenta creada con éxito")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No se pudo crear la cuenta")),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al registrar usuario")),
      );
    }
  }

  @override
  void dispose() {
    nombreCtrl.dispose();
    emailCtrl.dispose();
    cedulaCtrl.dispose();
    telefonoCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Crear cuenta")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: "Nombre completo"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Campo obligatorio" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Correo"),
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    v == null || !v.contains("@") ? "Correo inválido" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: cedulaCtrl,
                decoration: const InputDecoration(labelText: "Cédula"),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.length != 10 ? "Cédula inválida" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: telefonoCtrl,
                decoration: const InputDecoration(labelText: "Teléfono"),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v == null || v.length < 9 ? "Teléfono inválido" : null,
              ),
              const SizedBox(height: 12),

              // ✅ Password con ojito
              TextFormField(
                controller: passCtrl,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                obscureText: _obscure,
                validator: (v) =>
                    v == null || v.length < 8 ? "Mínimo 8 caracteres" : null,
              ),

              const SizedBox(height: 20),

              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _register,
                        child: const Text("Registrarse"),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

