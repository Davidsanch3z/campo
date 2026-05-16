import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// cloud_firestore no se usa directamente en este archivo
import 'core/theme/dark_theme.dart';
import 'core/constants/routes.dart';
import 'presentation/auth/auth_providers.dart';
import 'presentation/admin/admin_dashboard.dart';
import 'presentation/worker/worker_dashboard.dart';
import 'presentation/cattle/cattle_list_screen.dart';
import 'presentation/cattle/add_edit_cattle_screen.dart';
import 'presentation/cattle/cattle_detail_screen.dart';
import 'presentation/cattle/cattle_health_screen.dart';

final _router = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
    GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
    GoRoute(path: AppRoutes.admin, builder: (context, state) => const AdminDashboardScreen()),
      GoRoute(path: '/cattle', builder: (context, state) => const CattleListScreen()),
      GoRoute(path: '/cattle/add', builder: (context, state) => const AddEditCattleScreen()),
      GoRoute(path: '/cattle/:id', builder: (context, state) => CattleDetailScreen(id: state.params['id']!)),
      GoRoute(path: '/cattle/:id/edit', builder: (context, state) => AddEditCattleScreen(initial: null)),
      GoRoute(path: '/cattle/:id/health', builder: (context, state) => CattleHealthScreen(animalId: state.params['id']!)),
    GoRoute(path: AppRoutes.worker, builder: (context, state) => const WorkerDashboardScreen()),
  ],
);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'CampoApp',
      theme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}

// --- SplashScreen: verifica sesión y rol en Firestore ---
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Esperar pequeño delay para mostrar splash
    await Future.delayed(const Duration(milliseconds: 500));
    final result = await ref.read(authControllerProvider).getCurrentUser();
    result.fold((failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message), backgroundColor: Colors.red));
      context.go(AppRoutes.login);
    }, (user) {
      if (!mounted) return;
      if (user.role == 'admin') context.go(AppRoutes.admin); else context.go(AppRoutes.worker);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

// --- LoginScreen básico (email/contraseña) ---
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

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'El email es obligatorio';
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}");
    if (!emailRegex.hasMatch(value)) return 'Formato de email inválido';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'La contraseña es obligatoria';
    if (value.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final controller = ref.read(authControllerProvider);
      final res = await controller.signIn(email: _emailController.text.trim(), password: _passwordController.text.trim());
      res.fold((f) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message), backgroundColor: Colors.red));
      }, (_) {
        if (!mounted) return;
        context.go(AppRoutes.splash);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al iniciar sesión'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: _validateEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Contraseña'),
                    obscureText: true,
                    validator: _validatePassword,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _login,
                      child: _loading ? const CircularProgressIndicator() : const Text('Entrar'),
                    ),
                  ),
                  TextButton(onPressed: _forgotPassword, child: const Text('¿Olvidaste tu contraseña?')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _forgotPassword() {
    showDialog(
      context: context,
      builder: (context) {
        final _emailReset = TextEditingController();
        return AlertDialog(
          title: const Text('Recuperar contraseña'),
          content: TextField(controller: _emailReset, decoration: const InputDecoration(labelText: 'Email')),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
            ElevatedButton(onPressed: () async {
              try {
                final controller = ref.read(authControllerProvider);
                final res = await controller.sendPasswordReset(_emailReset.text.trim());
                res.fold((f) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message), backgroundColor: Colors.red));
                }, (_) {
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Correo enviado')));
                });
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al enviar correo'), backgroundColor: Colors.red));
              }
            }, child: const Text('Enviar')),
          ],
        );
      },
    );
  }
}

// Las pantallas de dashboard están en presentation/admin y presentation/worker.
