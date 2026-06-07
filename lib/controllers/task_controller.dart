// controllers/task_controller.dart
// Contrôleur principal : gestion des tâches (CRUD) + authentification
// Stockage : SharedPreferences (compatible web, Windows, Android, iOS)

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskController {

  // ─── Authentification ─────────────────────────────────────────────────────

  Future<bool> register(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();

    // Récupérer la liste des users existants
    final usersJson = prefs.getString('users') ?? '[]';
    final List<dynamic> users = jsonDecode(usersJson);

    // Vérifier si email déjà utilisé
    final exists = users.any((u) => u['email'] == email);
    if (exists) return false;

    // Ajouter le nouvel utilisateur
    users.add({'name': name, 'email': email, 'password': password});
    await prefs.setString('users', jsonEncode(users));
    return true;
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();

    final usersJson = prefs.getString('users') ?? '[]';
    final List<dynamic> users = jsonDecode(usersJson);

    final user = users.firstWhere(
      (u) => u['email'] == email && u['password'] == password,
      orElse: () => null,
    );

    if (user != null) {
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userName', user['name']);
      await prefs.setString('userEmail', email);
      return Map<String, dynamic>.from(user);
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userName');
    await prefs.remove('userEmail');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userName') ?? 'Utilisateur';
  }

  // ─── CRUD Tâches ─────────────────────────────────────────────────────────

  Future<List<Task>> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('tasks') ?? '[]';
    final List<dynamic> list = jsonDecode(json);
    return list.map((m) => Task.fromMap(Map<String, dynamic>.from(m))).toList();
  }

  Future<void> _saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(tasks.map((t) => t.toMap()).toList()));
  }

  // CREATE
  Future<void> addTask(Task task) async {
    final tasks = await _loadTasks();
    // Générer un ID simple
    final newId = tasks.isEmpty ? 1 : (tasks.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    task.id = newId;
    tasks.insert(0, task);
    await _saveTasks(tasks);
  }

  // READ ALL
  Future<List<Task>> getAllTasks() async {
    final tasks = await _loadTasks();
    tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tasks;
  }

  // UPDATE
  Future<void> updateTask(Task task) async {
    final tasks = await _loadTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) tasks[index] = task;
    await _saveTasks(tasks);
  }

  // UPDATE statut uniquement
  Future<void> toggleTask(int id, bool isCompleted) async {
    final tasks = await _loadTasks();
    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) tasks[index].isCompleted = isCompleted;
    await _saveTasks(tasks);
  }

  // DELETE
  Future<void> deleteTask(int id) async {
    final tasks = await _loadTasks();
    tasks.removeWhere((t) => t.id == id);
    await _saveTasks(tasks);
  }

  // Statistiques
  Future<Map<String, int>> getStats() async {
    final tasks = await _loadTasks();
    final total = tasks.length;
    final completed = tasks.where((t) => t.isCompleted).length;
    return {'total': total, 'completed': completed, 'pending': total - completed};
  }
}
