// models/task.dart
// Modèle de données représentant une tâche

class Task {
  int? id;
  String title;
  String description;
  String priority; // 'low', 'medium', 'high'
  String category;
  bool isCompleted;
  String createdAt;

  Task({
    this.id,
    required this.title,
    this.description = '',
    this.priority = 'medium',
    this.category = 'Général',
    this.isCompleted = false,
    required this.createdAt,
  });

  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'category': category,
      'isCompleted': isCompleted ? 1 : 0,
      'createdAt': createdAt,
    };
  }

  // Créer depuis Map SQLite
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      priority: map['priority'] ?? 'medium',
      category: map['category'] ?? 'Général',
      isCompleted: map['isCompleted'] == 1,
      createdAt: map['createdAt'],
    );
  }
}
