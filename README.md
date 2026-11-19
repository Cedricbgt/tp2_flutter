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
modifiable. La classification est **hybride** :

1. **Modèle local – Google ML Kit Image Labeling** (Android/iOS) : le modèle
   tourne sur le téléphone, sans réseau ni quota. Il renvoie des étiquettes
   (« Pizza », « Guitar », « Mountain »…) qu'une table de correspondance
   convertit en catégorie (`lib/services/local_category_classifier.dart`).
   Les confiances sont additionnées par catégorie ; la meilleure est retenue
   si son score atteint 0,6.
2. **Gemini (Firebase AI Logic)** en secours, si le modèle local n'est pas assez
   sûr (scènes abstraites : musée, spa…). La réponse est contrainte par un
   schéma JSON pour ne renvoyer qu'une catégorie connue
   (`lib/services/category_classifier.dart`). Sur le web, seul Gemini est utilisé.

Les deux implémentent l'interface `CategoryClassifier`, ce qui permet de les
combiner (`HybridCategoryClassifier`) et de les remplacer par un faux dans les
tests.

Firebase AI Logic est protégé par **App Check** (fournisseur debug en mode
debug, Play Integrity en release).

### Images utilisées pour tester l'IA

| Image | Catégorie attendue |
|-------|--------------------|
| Pizza | Cuisine |

## Lancer le projet

```bash
flutter pub get
flutter run
```

En mode debug, l'appli affiche dans les logs un jeton App Check
(`Firebase App Check debug token: …`) à enregistrer dans la console Firebase
(App Check → Applications → Gérer les jetons de débogage) pour que Gemini
réponde.

## Tests

```bash
flutter test
```
