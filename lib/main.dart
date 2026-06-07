import 'package:flutter/material.dart';
import 'controllers/task_controller.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';

void main() {
  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskManager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF9B59B6)),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final loggedIn = await TaskController().isLoggedIn();
    Navigator.pushReplacement(context,
      MaterialPageRoute(builder: (_) => loggedIn ? const HomeView() : const LoginView()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 90, height: 90,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF9B59B6), Color(0xFFE91E8C)]),
          ),
          child: const Icon(Icons.check_circle_outline, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 20),
        const Text('TaskManager',
          style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 40),
        const CircularProgressIndicator(color: Color(0xFF9B59B6)),
      ])),
    );
  }
}
