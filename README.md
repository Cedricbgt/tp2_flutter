# MIAGED

Application Flutter d'inscription à des activités (TP2 MIAGE – Développement Mobile).

## Comptes de test

| Login   | Password    |
|---------|-------------|
| `user1` | `password1` |
| `user2` | `password2` |

## Fonctionnalités

| User Story | État |
|------------|------|
| US#1 [MVP] Interface de login (vérification en base Firestore) | ✅ |
| US#2 [MVP] Liste des activités (BottomNavigationBar Activités / Panier / Profil) | ✅ |
| US#3 [MVP] Détail d'une activité et ajout au panier | ✅ |
| US#4 [MVP] Panier avec total et suppression | ✅ |
| US#5 [MVP] Profil utilisateur (modification, déconnexion) | ✅ |
| US#6 Ajout d'une activité avec catégorie détectée par IA | ✅ |

## IA : détection de la catégorie (US#6)

Quand une image est choisie, la catégorie (Sport, Shopping, Culture, Cuisine,
Nature, Musique, Bien-être, Autre) est détectée automatiquement et n'est pas
modifiable.

La détection utilise **Google ML Kit Image Labeling**, un modèle qui tourne
directement sur le téléphone : pas de réseau, pas de clé ni de quota, réponse
instantanée.

1. ML Kit renvoie des étiquettes avec un score de confiance
   (ex. pour une pizza : « Pizza 0.94, Food 0.94, Cuisine 0.88, Bread 0.77… »).
2. Une table de correspondance (`labelCategories` dans
   `lib/services/mlkit_category_classifier.dart`) associe chaque étiquette
   connue à une catégorie.
3. Les scores sont additionnés par catégorie ; la meilleure est retenue si son
   score atteint 0,6, sinon la catégorie est « Autre ».

La classification passe par l'interface `CategoryClassifier`, remplacée par un
faux dans les tests de widgets. La logique de correspondance est testée dans
`test/mlkit_category_classifier_test.dart`.

ML Kit ne fonctionne que sur Android et iOS.

### Images utilisées pour tester l'IA

| Image | Catégorie attendue |
|-------|--------------------|
| Pizza | Cuisine |

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```
