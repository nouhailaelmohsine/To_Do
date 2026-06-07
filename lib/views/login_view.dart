// views/login_view.dart - Dark mode

import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import 'register_view.dart';
import 'home_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _ctrl = TaskController();
  bool _loading = false;
  bool _obscure = true;

  static const Color bg      = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color purple  = Color(0xFF9B59B6);
  static const Color pink    = Color(0xFFE91E8C);
  static const Color textMain= Color(0xFFFFFFFF);
  static const Color textSub = Color(0xFF9E9E9E);

  InputDecoration _inputDeco(String label, IconData icon, {Widget? suffix}) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: textSub),
    prefixIcon: Icon(icon, color: textSub),
    suffixIcon: suffix,
    filled: true,
    fillColor: surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple)),
  );

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final user = await _ctrl.login(_emailCtrl.text.trim(), _passCtrl.text);
    setState(() => _loading = false);
    if (user != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeView()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Email ou mot de passe incorrect'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(children: [
          // Logo
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [purple, pink]),
            ),
            child: const Icon(Icons.check_circle_outline, size: 44, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text('TaskManager', style: TextStyle(color: textMain, fontSize: 30, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Gérez vos tâches efficacement', style: TextStyle(color: textSub, fontSize: 13)),
          const SizedBox(height: 40),

          // Formulaire
          Form(key: _formKey, child: Column(children: [
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: textMain),
              decoration: _inputDeco('Email', Icons.email_outlined),
              validator: (v) => v == null || !v.contains('@') ? 'Email invalide' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passCtrl,
              obscureText: _obscure,
              style: const TextStyle(color: textMain),
              decoration: _inputDeco('Mot de passe', Icons.lock_outlined,
                suffix: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: textSub),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )),
              validator: (v) => v == null || v.length < 6 ? 'Minimum 6 caractères' : null,
            ),
            const SizedBox(height: 28),

            // Bouton
            GestureDetector(
              onTap: _loading ? null : _login,
              child: Container(
                width: double.infinity, height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [purple, pink]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: _loading
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : const Text('Se connecter', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ])),

          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterView())),
            child: RichText(text: const TextSpan(children: [
              TextSpan(text: "Pas encore de compte ? ", style: TextStyle(color: textSub)),
              TextSpan(text: "S'inscrire", style: TextStyle(color: purple, fontWeight: FontWeight.bold)),
            ])),
          ),
        ]),
      ))),
    );
  }

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }
}
