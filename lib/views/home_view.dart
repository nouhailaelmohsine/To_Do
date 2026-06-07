// views/home_view.dart - Dark mode redesign

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/task_controller.dart';
import '../models/task.dart';
import 'add_task_view.dart';
import 'edit_task_view.dart';
import 'login_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TaskController _controller = TaskController();
  List<Task> _tasks = [];
  String _userName = '';
  Map<String, int> _stats = {'total': 0, 'completed': 0, 'pending': 0};
  String _filterCategory = 'Toutes';
  bool _showCompleted = true;
  String _searchQuery = '';

  final List<String> _categories = ['Toutes','Général','Travail','Personnel','Études','Santé','Courses'];

  // ── Palette dark ──────────────────────────────────────────
  static const Color bg       = Color(0xFF121212);
  static const Color surface  = Color(0xFF1E1E1E);
  static const Color card     = Color(0xFF252525);
  static const Color purple   = Color(0xFF9B59B6);
  static const Color pink     = Color(0xFFE91E8C);
  static const Color textMain = Color(0xFFFFFFFF);
  static const Color textSub  = Color(0xFF9E9E9E);

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    final tasks = await _controller.getAllTasks();
    final stats = await _controller.getStats();
    final name  = await _controller.getUserName();
    setState(() { _tasks = tasks; _stats = stats; _userName = name; });
  }

  List<Task> get _filtered => _tasks.where((t) {
    final catOk  = _filterCategory == 'Toutes' || t.category == _filterCategory;
    final doneOk = _showCompleted || !t.isCompleted;
    final srchOk = _searchQuery.isEmpty || t.title.toLowerCase().contains(_searchQuery.toLowerCase());
    return catOk && doneOk && srchOk;
  }).toList();

  Future<void> _logout() async {
    await _controller.logout();
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const LoginView()), (_) => false);
  }

  Future<void> _deleteTask(int id) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Supprimer', style: TextStyle(color: textMain)),
      content: const Text('Confirmer la suppression ?', style: TextStyle(color: textSub)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler', style: TextStyle(color: textSub))),
        TextButton(onPressed: () => Navigator.pop(ctx, true),  child: const Text('Supprimer', style: TextStyle(color: pink))),
      ],
    ));
    if (ok == true) { await _controller.deleteTask(id); _loadData(); }
  }

  Color _priorityColor(String p) => p == 'high' ? pink : p == 'low' ? Colors.green : Colors.orange;
  String _priorityLabel(String p) => p == 'high' ? 'Haute' : p == 'low' ? 'Faible' : 'Moyenne';

  String _formatDate(String iso) {
    try { return DateFormat('d MMM', 'fr').format(DateTime.parse(iso)); } catch (_) { return ''; }
  }

  double get _progress {
    if (_stats['total'] == 0) return 0;
    return (_stats['completed']! / _stats['total']!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(children: [
          // ── Header ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Vous avez ${_stats['pending']} tâche(s)',
                  style: const TextStyle(color: textMain, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Row(children: [
                  Text("aujourd'hui à compléter", style: const TextStyle(color: textMain, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  const Text('✏️', style: TextStyle(fontSize: 20)),
                ]),
                const SizedBox(height: 4),
                Text('Bonjour, $_userName 👋', style: const TextStyle(color: textSub, fontSize: 13)),
              ])),
              // Avatar
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [purple, pink]),
                ),
                child: Center(child: Text(
                  _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                )),
              ),
            ]),
          ),

          const SizedBox(height: 20),

          // ── Search ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: const TextStyle(color: textMain),
                decoration: const InputDecoration(
                  hintText: 'Rechercher une tâche...',
                  hintStyle: TextStyle(color: textSub),
                  prefixIcon: Icon(Icons.search, color: textSub),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Progress ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Progression', style: TextStyle(color: textMain, fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('${(_progress * 100).toInt()}%', style: const TextStyle(color: purple, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 4),
                Text('${_stats['completed']}/${_stats['total']} tâches complétées',
                  style: const TextStyle(color: textSub, fontSize: 12)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: card,
                    valueColor: const AlwaysStoppedAnimation<Color>(purple),
                  ),
                ),
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // ── Filtres catégorie ────────────────────────────
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = _categories[i];
                final sel = _filterCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _filterCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: sel ? const LinearGradient(colors: [purple, pink]) : null,
                      color: sel ? null : surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(cat, style: TextStyle(
                      color: sel ? Colors.white : textSub,
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                    )),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // ── Toggle ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(children: [
              const Text("Afficher terminées", style: TextStyle(color: textSub, fontSize: 12)),
              const Spacer(),
              Switch(
                value: _showCompleted,
                onChanged: (v) => setState(() => _showCompleted = v),
                activeColor: purple,
                inactiveTrackColor: surface,
              ),
            ]),
          ),

          // ── Liste tâches ─────────────────────────────────
          Expanded(child: _filtered.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.inbox_outlined, size: 56, color: textSub.withOpacity(0.4)),
                const SizedBox(height: 12),
                const Text('Aucune tâche', style: TextStyle(color: textSub)),
              ]))
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _taskCard(_filtered[i]),
              ),
          ),
        ]),
      ),

      // ── FAB ──────────────────────────────────────────────
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [purple, pink]),
          borderRadius: BorderRadius.circular(30),
        ),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final r = await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddTaskView()));
            if (r == true) _loadData();
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
        ),
      ),

      // ── Drawer logout ─────────────────────────────────────
      drawer: Drawer(
        backgroundColor: surface,
        child: Column(children: [
          const SizedBox(height: 60),
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [purple, pink])),
            child: Center(child: Text(
              _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            )),
          ),
          const SizedBox(height: 12),
          Text(_userName, style: const TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: pink),
            title: const Text('Déconnexion', style: TextStyle(color: pink)),
            onTap: _logout,
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _taskCard(Task task) {
    final pColor = _priorityColor(task.priority);
    return GestureDetector(
      onTap: () async {
        final r = await Navigator.push(context,
          MaterialPageRoute(builder: (_) => EditTaskView(task: task)));
        if (r == true) _loadData();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: pColor, width: 3)),
        ),
        child: Row(children: [
          // Checkbox circulaire
          GestureDetector(
            onTap: () async {
              await _controller.toggleTask(task.id!, !task.isCompleted);
              _loadData();
            },
            child: Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.isCompleted ? purple : Colors.transparent,
                border: Border.all(color: task.isCompleted ? purple : textSub, width: 2),
              ),
              child: task.isCompleted
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
            ),
          ),
          const SizedBox(width: 12),
          // Contenu
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.title,
              style: TextStyle(
                color: task.isCompleted ? textSub : textMain,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: textSub,
              ),
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(task.description, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: textSub, fontSize: 12)),
            ],
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.calendar_today_outlined, size: 11, color: textSub),
              const SizedBox(width: 4),
              Text(_formatDate(task.createdAt), style: const TextStyle(color: textSub, fontSize: 11)),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: pColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_priorityLabel(task.priority),
                  style: TextStyle(color: pColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ]),
          ])),
          // Delete
          IconButton(
            icon: const Icon(Icons.delete_outline, color: textSub, size: 20),
            onPressed: () => _deleteTask(task.id!),
          ),
        ]),
      ),
    );
  }
}
