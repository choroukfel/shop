## Comptes de test

| Login | Password |
|-------|----------|
| `user1@fashionstore.com` | `password1` |
| `user2@fashionstore.com` | `password2` |

## Lancer le projet

```bash
flutter pub get
flutter run -d chrome
```
Tests : `flutter analyze` puis `flutter test`.

## Fonctionnalités

| User Story | Statut |
|------------|--------|
| US#1 Login (Firebase Auth, log console en cas d'échec, champs vides gérés) | 
| US#2 Liste des vêtements (barre Acheter / Panier / Profil, données Firestore) | 
| US#3 Détail d'un vêtement (Retour, Ajouter au panier) | 
| US#4 Panier (total général, suppression avec total mis à jour) | 
| US#5 Profil (login lecture seule, password masqué, code postal numérique, Valider, Se déconnecter) |
| US#6 Ajout d'un vêtement avec catégorie détectée par IA | 

Bonus : création de compte, recherche et filtres par catégorie, badge du panier, design animé et responsive.


## Architecture

- `lib/models` : Vetement, ArticlePanier, ProfilUtilisateur
- `lib/services` : accès Firebase (auth, vêtements, panier, profil, IA)
- `lib/screens` : un écran par user story
- `lib/widgets`, `lib/theme`, `lib/utils` : composants, thème, formatage
- `test/` : tests unitaires et de widgets

