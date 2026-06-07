## Architecture MVC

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

