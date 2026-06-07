// views/edit_task_view.dart - Dark mode

import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../models/task.dart';

class EditTaskView extends StatefulWidget {
  final Task task;
  const EditTaskView({super.key, required this.task});
  @override
  State<EditTaskView> createState() => _EditTaskViewState();
}

class _EditTaskViewState extends State<EditTaskView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  final _ctrl = TaskController();
  late String _priority;
  late String _category;

  static const Color bg      = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color card    = Color(0xFF252525);
  static const Color purple  = Color(0xFF9B59B6);
  static const Color pink    = Color(0xFFE91E8C);
  static const Color textMain= Color(0xFFFFFFFF);
  static const Color textSub = Color(0xFF9E9E9E);

  final List<String> _categories = ['Général','Travail','Personnel','Études','Santé','Courses'];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task.title);
    _descCtrl  = TextEditingController(text: widget.task.description);
    _priority  = widget.task.priority;
    _category  = widget.task.category;
  }

  InputDecoration _deco(String label, IconData icon, {int? maxLines}) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: textSub),
    prefixIcon: Icon(icon, color: textSub),
    filled: true,
    fillColor: surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple)),
    alignLabelWithHint: maxLines != null && maxLines > 1,
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await _ctrl.updateTask(Task(
      id: widget.task.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      priority: _priority,
      category: _category,
      isCompleted: widget.task.isCompleted,
      createdAt: widget.task.createdAt,
    ));
    Navigator.pop(context, true);
  }

  Future<void> _delete() async {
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
    if (ok == true) {
      await _ctrl.deleteTask(widget.task.id!);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: textMain,
        elevation: 0,
        title: const Text('Modifier la tâche', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          TextFormField(
            controller: _titleCtrl,
            style: const TextStyle(color: textMain),
            decoration: _deco('Titre', Icons.title),
            validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _descCtrl,
            maxLines: 4,
            style: const TextStyle(color: textMain),
            decoration: _deco('Description', Icons.description_outlined, maxLines: 4),
          ),
          const SizedBox(height: 24),

          const Text('Priorité', style: TextStyle(color: textMain, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          Row(children: [
            _priBtn('low',    'Faible',  Colors.green),
            const SizedBox(width: 10),
            _priBtn('medium', 'Moyenne', Colors.orange),
            const SizedBox(width: 10),
            _priBtn('high',   'Haute',   pink),
          ]),
          const SizedBox(height: 24),

          const Text('Catégorie', style: TextStyle(color: textMain, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
            child: DropdownButton<String>(
              value: _categories.contains(_category) ? _category : 'Général',
              isExpanded: true,
              dropdownColor: card,
              style: const TextStyle(color: textMain),
              underline: const SizedBox(),
              icon: const Icon(Icons.keyboard_arrow_down, color: textSub),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
          ),
          const SizedBox(height: 36),

          // Boutons Edit / Delete
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: _delete,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pink.withOpacity(0.5)),
                ),
                child: const Center(child: Text('Supprimer',
                  style: TextStyle(color: pink, fontSize: 15, fontWeight: FontWeight.bold))),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(
              onTap: _save,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [purple, pink]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: Text('Mettre à jour',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
              ),
            )),
          ]),
        ])),
      ),
    );
  }

  Widget _priBtn(String value, String label, Color color) {
    final sel = _priority == value;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _priority = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: sel ? color.withOpacity(0.2) : surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: sel ? color : Colors.transparent, width: 1.5),
        ),
        child: Center(child: Text(label,
          style: TextStyle(color: sel ? color : textSub,
            fontWeight: sel ? FontWeight.bold : FontWeight.normal, fontSize: 13))),
      ),
    ));
  }

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }
}
