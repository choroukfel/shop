# Fashion Store – TP2 Développement Mobile (MIAGE / EMSI)

Application Flutter de vente de vêtements connectée à Firebase (Authentication + Cloud Firestore) avec une fonctionnalité d'IA (Firebase AI Logic / Gemini) qui détermine automatiquement la catégorie d'un vêtement à partir de sa photo.

## Utilisateurs de test

| Login | Password |
|-------|----------|
| `user1@fashionstore.com` | `password1` |
| `user2@fashionstore.com` | `password2` |

## Lancer le projet

```bash
flutter pub get
flutter run -d chrome
```

Tests et analyse statique :

```bash
flutter analyze
flutter test
```

## Fonctionnalités réalisées

| User Story | Statut |
|------------|--------|
| US#1 [MVP] Interface de login (Firebase Authentication, log console en cas d'échec, champs vides gérés) | Réalisée |
| US#2 [MVP] Liste des vêtements (BottomNavigationBar Acheter / Panier / Profil, données Firestore) | Réalisée |
| US#3 [MVP] Détail d'un vêtement (image, titre, catégorie, taille, marque, prix, Retour, Ajouter au panier) | Réalisée |
| US#4 [MVP] Panier (liste, total général, croix de suppression mise à jour en temps réel) | Réalisée |
| US#5 [MVP] Profil (login en lecture seule, password masqué, anniversaire, adresse, code postal numérique, ville, Valider, Se déconnecter) | Réalisée |
| US#6 Ajout d'un vêtement avec catégorie détectée par IA | Réalisée |

Bonus :

- création de compte ;
- recherche par titre ou marque et filtres par catégorie dans le catalogue ;
- badge indiquant le nombre d'articles sur l'onglet Panier ;
- design « mode » : dégradés violet / rose / orange, animations d'apparition en cascade, cartes qui s'agrandissent au survol, barre de navigation animée, transitions zoom entre les écrans et animation Hero entre la liste et le détail ;
- design responsive (grille adaptée à la largeur, vérifié par des tests sur petit écran) ;
- application en français (sélecteur de date de l'anniversaire localisé) ;
- tests unitaires et tests de widgets pour chaque User Story.

## Intelligence artificielle (US#6)

Lors de l'ajout d'un vêtement, la photo choisie est envoyée au modèle multimodal **Gemini** (`gemini-3.5-flash-lite`) via **Firebase AI Logic**. Le modèle répond au format JSON contraint par un schéma (`enum`) parmi les catégories : Pantalon, Short, Haut, Pull, Veste, Robe, Jupe, Chaussures, Accessoire, Autre. Le champ catégorie n'est pas éditable : il est rempli uniquement par l'IA (un bouton permet de relancer l'analyse).

Le service fonctionne sur Android et sur le Web, sans modèle à embarquer dans l'application.

Configuration nécessaire : console Firebase → **AI Logic** → *Get started* → **Gemini Developer API** (gratuit avec le plan Spark).

## Architecture

```
lib/
├── main.dart                  Initialisation Firebase et thème
├── models/                    Vetement, ArticlePanier, ProfilUtilisateur
├── services/                  Accès Firebase (auth, vêtements, panier, profil, classification IA)
├── screens/                   AuthGate, Login, Inscription, Home, Catalogue, Détail, Panier, Profil, Ajout
├── widgets/                   Carte vêtement, image (URL ou base64), composants de design animés
├── theme/                     Couleurs et thème Material 3
└── utils/                     Formatage (prix, dates) et filtrage du catalogue
test/                          Tests unitaires et tests de widgets (services simulés)
```

Les écrans ne parlent pas directement à Firebase : ils passent par les services, qui sont injectables et peuvent donc être remplacés par des faux dans les tests.

## Modèle de données Firestore

- `clothes/{id}` : `nom`, `categorie`, `marque`, `taille`, `prix`, `imageUrl`, `description`
- `users/{uid}` : `nom`, `email`, `anniversaire`, `adresse`, `codePostal`, `ville`
- `users/{uid}/cart/{id}` : `vetementId`, `nom`, `taille`, `prix`, `imageUrl`

Les images ajoutées depuis l'application sont compressées (800 px, qualité 70) et stockées en base64 dans le document Firestore, ce qui évite d'avoir besoin de Firebase Storage (payant).
