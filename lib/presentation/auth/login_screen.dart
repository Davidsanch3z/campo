import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/app_button.dart';
import 'auth_providers.dart';

/// Pantalla de inicio de sesión con diseño agro profesional
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'El email es obligatorio';
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}");
    if (!emailRegex.hasMatch(value)) return 'Formato de email inválido';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'La contraseña es obligatoria';
    if (value.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final controller = ref.read(authControllerProvider);
      final res = await controller.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      res.fold(
        (f) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(f.message),
              backgroundColor: AppColors.danger,
            ),
          );
        },
        (_) {
          if (!mounted) return;
          context.go(AppRoutes.splash);
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al iniciar sesión'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _forgotPassword() {
    final emailReset = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text('Recuperar contraseña', style: AppTextStyles.h3),
          content: TextField(
            controller: emailReset,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(TablerIcons.mail, size: 18),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancelar',
                style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final controller = ref.read(authControllerProvider);
                  final res = await controller.sendPasswordReset(
                    emailReset.text.trim(),
                  );
                  res.fold(
                    (f) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(f.message),
                          backgroundColor: AppColors.danger,
                        ),
                      );
                    },
                    (_) {
                      if (!mounted) return;
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Correo de recuperación enviado'),
                          backgroundColor: AppColors.fieldGreen,
                        ),
                      );
                    },
                  );
                } catch (_) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Error al enviar correo'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              },
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sky4,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),
              // Logo
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.sky3, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.sky.withOpacity(0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  TablerIcons.plant_2,
                  color: AppColors.fieldGreen,
                  size: 26,
                ),
              ),
              const SizedBox(height: 20),
              Text('Bienvenido', style: AppTextStyles.h1),
              const SizedBox(height: 4),
              Text('Gestión de tu finca', style: AppTextStyles.caption),
              const SizedBox(height: 28),

              // Formulario
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Email
                    TextFormField(
                      controller: _emailController,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(TablerIcons.mail, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Contraseña
                    TextFormField(
                      controller: _passwordController,
                      validator: _validatePassword,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(TablerIcons.lock, size: 18),
                        suffixIcon: GestureDetector(
                          onTap: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                          child: Icon(
                            _obscurePassword
                                ? TablerIcons.eye_off
                                : TablerIcons.eye,
                            size: 18,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Botón login
                    AppButton(
                      text: 'Iniciar sesión',
                      icon: TablerIcons.login,
                      isLoading: _loading,
                      onPressed: _login,
                    ),
                    const SizedBox(height: 10),

                    // Olvidé contraseña
                    TextButton(
                      onPressed: _forgotPassword,
                      child: Text(
                        '¿Olvidaste tu contraseña?',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.sky,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Divider
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: AppColors.sky3, thickness: 0.5),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Rol de acceso', style: AppTextStyles.caption),
                  ),
                  const Expanded(
                    child: Divider(color: AppColors.sky3, thickness: 0.5),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Cards de rol
              Row(
                children: [
                  Expanded(
                    child: _RoleCard(
                      title: 'Administrador',
                      icon: TablerIcons.crown,
                      iconColor: AppColors.sky,
                      borderColor: AppColors.sky3,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RoleCard(
                      title: 'Trabajador',
                      icon: TablerIcons.user,
                      iconColor: AppColors.fieldGreen,
                      borderColor: AppColors.green3,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta informativa de rol de acceso
class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color borderColor;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
