// views/register_view.dart - Dark mode

import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import 'home_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});
  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _ctrl = TaskController();
  bool _loading = false;
  bool _obscure = true;

  static const Color bg      = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color purple  = Color(0xFF9B59B6);
  static const Color pink    = Color(0xFFE91E8C);
  static const Color textMain= Color(0xFFFFFFFF);
  static const Color textSub = Color(0xFF9E9E9E);

  InputDecoration _deco(String label, IconData icon, {Widget? suffix}) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: textSub),
    prefixIcon: Icon(icon, color: textSub),
    suffixIcon: suffix,
    filled: true,
    fillColor: surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple)),
  );

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await _ctrl.register(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text);
    if (ok) {
      await _ctrl.login(_emailCtrl.text.trim(), _passCtrl.text);
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const HomeView()), (_) => false);
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Email déjà utilisé'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(children: [
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [purple, pink])),
            child: const Icon(Icons.person_add_outlined, size: 36, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text('Créer un compte', style: TextStyle(color: textMain, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),

          Form(key: _formKey, child: Column(children: [
            TextFormField(
              controller: _nameCtrl,
              style: const TextStyle(color: textMain),
              decoration: _deco('Nom complet', Icons.person_outlined),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: textMain),
              decoration: _deco('Email', Icons.email_outlined),
              validator: (v) => v == null || !v.contains('@') ? 'Email invalide' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passCtrl,
              obscureText: _obscure,
              style: const TextStyle(color: textMain),
              decoration: _deco('Mot de passe', Icons.lock_outlined,
                suffix: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: textSub),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )),
              validator: (v) => v == null || v.length < 6 ? 'Minimum 6 caractères' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              style: const TextStyle(color: textMain),
              decoration: _deco('Confirmer le mot de passe', Icons.lock_outlined),
              validator: (v) => v != _passCtrl.text ? 'Les mots de passe ne correspondent pas' : null,
            ),
            const SizedBox(height: 28),

            GestureDetector(
              onTap: _loading ? null : _register,
              child: Container(
                width: double.infinity, height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [purple, pink]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: _loading
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : const Text("S'inscrire", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ])),

          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: RichText(text: const TextSpan(children: [
              TextSpan(text: 'Déjà un compte ? ', style: TextStyle(color: textSub)),
              TextSpan(text: 'Se connecter', style: TextStyle(color: purple, fontWeight: FontWeight.bold)),
            ])),
          ),
        ]),
      ))),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }
}
