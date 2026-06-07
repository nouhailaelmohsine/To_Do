# TaskManager - Application Flutter

> Mini-Projet Flutter | 2ème Année Cycle Ingénieur | 2025/2026

Application mobile de gestion des tâches développée avec Flutter, respectant l'architecture MVC.

---

## Aperçu

TaskManager permet de créer, organiser et suivre ses tâches quotidiennes avec une interface moderne et intuitive.

---

## Fonctionnalités

### Authentification
- Inscription (nom, email, mot de passe)
- Connexion sécurisée
- Session persistante (SharedPreferences)
- Déconnexion

### Gestion des tâches (CRUD complet)
- ✅ **Créer** une tâche avec titre, description, priorité, catégorie
- ✅ **Lire** la liste de toutes les tâches
- ✅ **Modifier** une tâche existante
- ✅ **Supprimer** une tâche (avec confirmation)
- ✅ Marquer comme terminée / en cours

### Filtres & Statistiques
- Filtre par catégorie (Travail, Personnel, Études, Santé, Courses...)
- Affichage/masquage des tâches terminées
- Tableau de bord avec total / terminées / en cours

### Design
- Interface moderne avec gradient violet/bleu
- Validation des formulaires
- Indicateurs de priorité colorés (Faible, Moyenne, Haute)
- Pull-to-refresh

---

## Architecture MVC

```
lib/
├── main.dart                    # Point d'entrée + SplashScreen
├── models/
│   └── task.dart                # Modèle de données Task
├── controllers/
│   └── task_controller.dart     # Logique métier : CRUD SQLite + Auth
└── views/
    ├── login_view.dart          # Écran de connexion
    ├── register_view.dart       # Écran d'inscription
    ├── home_view.dart           # Écran principal (liste + stats)
    ├── add_task_view.dart       # Formulaire d'ajout
    └── edit_task_view.dart      # Formulaire de modification
```

| Couche | Rôle |
|--------|------|
| **Model** | Structure des données (`Task`), mapping SQLite |
| **View** | Interfaces graphiques Flutter (Widgets) |
| **Controller** | Logique métier, accès base de données, authentification |

---

## Technologies utilisées

| Technologie | Usage |
|-------------|-------|
| Flutter / Dart | Framework mobile |
| SQLite (`sqflite`) | Stockage local des tâches et utilisateurs |
| SharedPreferences | Persistance de la session utilisateur |
| intl | Formatage des dates |
| Material 3 | Design system |

---

## Installation & Exécution

### Prérequis
- Flutter SDK ≥ 3.0.0
- Android Studio ou VS Code
- Émulateur Android / iOS ou appareil physique

### Étapes

```bash
# 1. Cloner le dépôt
git clone https://github.com/VOTRE_USERNAME/task_manager.git
cd task_manager

# 2. Installer les dépendances
flutter pub get

# 3. Lancer l'application
flutter run
```

---

## Captures d'écran

| Splash | Login | Register |
|--------|-------|----------|
| *(ajouter captures)* | *(ajouter captures)* | *(ajouter captures)* |

| Home | Ajouter | Modifier |
|------|---------|---------|
| *(ajouter captures)* | *(ajouter captures)* | *(ajouter captures)* |

---

## Auteurs

- **Membre 1** : [Prénom Nom]
- **Membre 2** : [Prénom Nom]

---

## Encadrant

- [Nom du professeur]

---

*Projet réalisé dans le cadre du cours de Développement Mobile - ENSA*
