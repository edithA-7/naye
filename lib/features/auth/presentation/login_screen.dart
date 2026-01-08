import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:starshot/core/config/theme.dart';
import 'package:starshot/core/session/user_role.dart';
import 'package:starshot/features/auth/application/auth_controller.dart';

// Si tienes pantalla de registro, asegurate de que la ruta '/register' exista en routes.dart.
// O importala aqui directamente.

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Clave para validar el formulario
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthController _authController = AuthController();

  bool _isLoading = false;
  bool _isObscure = true;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _ready = true);
    });
  }

  /// ---------------------------------------------------
  /// LOGICA DE CONEXION (LOGIN)
  /// ---------------------------------------------------
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final session = await _authController.signIn(email, password);

      if (!mounted) return;

      if (session == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Credenciales incorrectas"),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      if (!mounted) return;

      final targetRoute =
          session.role == UserRole.admin ? '/admin' : '/user/home';
      Navigator.pushNamedAndRemoveUntil(context, targetRoute, (_) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al iniciar sesion"),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientTop = StarshotTheme.iosGradientTop;
    final gradientBottom = StarshotTheme.iosGradientBottom;
    final accent = StarshotTheme.iosAccent;
    final accentSoft = StarshotTheme.iosAccentSoft;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final tertiaryLabel = CupertinoColors.tertiaryLabel.resolveFrom(context);

    return Scaffold(
      backgroundColor: gradientTop,
      body: CupertinoTheme(
        data: CupertinoThemeData(
          brightness: Brightness.light,
          primaryColor: accent,
          scaffoldBackgroundColor: gradientTop,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradientTop, gradientBottom],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: accentSoft.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: AnimatedOpacity(
                        opacity: _ready ? 1 : 0,
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOut,
                        child: AnimatedSlide(
                          offset: _ready ? Offset.zero : const Offset(0, 0.03),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOut,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: accent,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: accent.withValues(
                                                alpha: 0.25,
                                              ),
                                              blurRadius: 18,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          CupertinoIcons.camera,
                                          color: CupertinoColors.white,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "STARSHOT",
                                              style: TextStyle(
                                                fontSize: 26,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              "Iniciar sesion",
                                              style: TextStyle(
                                                fontSize: 16,
                                                color:
                                                    CupertinoColors.systemGrey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    "Accede a tu cuenta",
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: label,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Continua para gestionar tus desafios y fotos.",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: secondaryLabel,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Form(
                                    key: _formKey,
                                    child: CupertinoFormSection.insetGrouped(
                                      margin: EdgeInsets.zero,
                                      backgroundColor: Colors.transparent,
                                      decoration: const BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                      children: [
                                        CupertinoTextFormFieldRow(
                                          controller: _emailController,
                                          placeholder: "Correo electronico",
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          autocorrect: false,
                                          textInputAction: TextInputAction.next,
                                          prefix:
                                              const Icon(CupertinoIcons.mail),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Por favor ingresa tu correo';
                                            }
                                            if (!value.contains('@')) {
                                              return 'Ingresa un correo valido';
                                            }
                                            return null;
                                          },
                                        ),
                                        FormField<String>(
                                          validator: (value) {
                                            final v = value ?? '';
                                            if (v.isEmpty) {
                                              return 'Por favor ingresa tu contrasena';
                                            }
                                            return null;
                                          },
                                          builder: (field) {
                                            return CupertinoFormRow(
                                              error: field.errorText == null
                                                  ? null
                                                  : Text(field.errorText!),
                                              child: CupertinoTextField
                                                  .borderless(
                                                controller:
                                                    _passwordController,
                                                placeholder: "Contrasena",
                                                obscureText: _isObscure,
                                                autocorrect: false,
                                                enableSuggestions: false,
                                                textInputAction:
                                                    TextInputAction.done,
                                                prefix: const Icon(
                                                  CupertinoIcons.lock,
                                                ),
                                                suffix: CupertinoButton(
                                                  padding: EdgeInsets.zero,
                                                  minimumSize:
                                                      const Size(0, 0),
                                                  onPressed: () {
                                                    setState(() {
                                                      _isObscure = !_isObscure;
                                                    });
                                                  },
                                                  child: Text(
                                                    _isObscure
                                                        ? "Ver"
                                                        : "Ocultar",
                                                    style: TextStyle(
                                                      color: accent,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                onChanged: field.didChange,
                                                onSubmitted: (_) => _submit(),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    height: 52,
                                    child: CupertinoButton.filled(
                                      onPressed:
                                          _isLoading ? null : _submit,
                                      padding: EdgeInsets.zero,
                                      borderRadius: BorderRadius.circular(16),
                                      child: _isLoading
                                          ? const CupertinoActivityIndicator()
                                          : const Text(
                                              "Iniciar sesion",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  CupertinoButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () => Navigator.pushNamed(
                                              context,
                                              '/register',
                                            ),
                                    padding: EdgeInsets.zero,
                                    child: const Text("Crear cuenta"),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Al continuar aceptas los terminos y la politica de privacidad.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tertiaryLabel,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
