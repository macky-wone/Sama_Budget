# SamaBudget — Application de Gestion Budgétaire Personnelle

> **« Chaque franc compte. »**  
> **SamaBudget** est une application mobile et web moderne développée avec **Flutter**, **Riverpod**, **GoRouter** et **Firebase (Authentication & Cloud Firestore)**. Elle permet aux étudiants et particuliers de suivre leurs dépenses et revenus en **FCFA**, de paramétrer leurs propres plafonds budgétaires par catégorie et de visualiser leurs statistiques financières en temps réel.

---

## Fonctionnalités Principales

### 1. Écran d'Introduction (Onboarding 3 étapes)
- Affiché **uniquement lors de la première ouverture** de l'application avant l'écran de connexion (mémorisé localement sur l'appareil/navigateur).
- Parcours interactif en 3 étapes (`01 / 03` à `03 / 03`) avec barre de progression, bouton **Passer** et illustration 3D :
  1. **Votre Argent, Jours Meilleurs** — *Épargnez, dépensez et gérez votre budget — tout au même endroit.*
  2. **Vos Budgets, Sur Mesure** — *Créez, modifiez et ajustez librement vos plafonds par catégorie selon vos besoins.*
  3. **Vos Finances, Sous Contrôle** — *Suivez vos opérations en temps réel et recevez des alertes avant tout dépassement.*

### 2. Authentification & Profil Utilisateur (Firebase Auth)
- **Inscription avec Nom d'utilisateur définitif** : Lors de la création du compte (`/inscription`), l'utilisateur choisit son **Nom d'utilisateur** (définitif), son adresse e-mail et son mot de passe.
- **Connexion & Mot de passe oublié** : Connexion sécurisée (`/connexion`) et envoi d'e-mail de réinitialisation (`/mot-de-passe-oublie`).
- **En-tête personnalisé & Fiche Profil** : Affichage direct du nom d'utilisateur choisi en haut de l'application et dans la fenêtre modale **Mon compte** avec déconnexion instantanée.

### 3. Tableau de Bord & Gestion des Opérations (Dépenses / Revenus)
- **Carte de solde en temps réel** : Solde disponible, total des revenus et total des dépenses en **FCFA**.
- **Ajout intelligent d'opérations** :
  - **Dépense** : Saisie du montant (chiffres uniquement), du **libellé** descriptif, de la catégorie (*Alimentation*, *Transport*, *Logement*, *Études*, *Loisirs*, *Santé*, *Téléphone et internet*, *Transfert mobile money*, *Tontine*), du moyen de paiement (*Espèces*, *Wave*, *Orange Money*, *Banque*) et de la date.
  - **Revenu** : Formulaire simplifié **sans champ libellé** inutile — l'utilisateur sélectionne directement le montant et la catégorie de revenu (*Bourse*, *Salaire*, *Aide familiale*, *Petits boulots*).
- **Modification & Suppression** : Chaque opération enregistrée peut être modifiée ou supprimée à tout moment depuis l'accueil ou l'onglet **Historique**.
- **Historique & Recherche** : Filtrage instantané par type (*Tout*, *Dépenses*, *Revenus*) et barre de recherche par mot-clé, catégorie ou moyen de paiement.

### 4. Budgets Mensuels 100 % Personnalisables
- **Aucun montant fixe imposé** : Le budget démarre à `0 FCFA` et l'utilisateur paramètre lui-même ses plafonds.
- **CRUD complet synchronisé avec Firestore** :
  - **Créer** un budget pour une catégorie de dépense avec un plafond mensuel en FCFA.
  - **Modifier** le plafond ou la catégorie d'un budget existant.
  - **Supprimer** un budget avec confirmation.
- **Indicateurs visuels & Alertes** :
  - Barre de progression dynamique par catégorie et globale : **Vert sauge** (< 80 %), **Orange** (≥ 80 % du plafond) et **Rouge** (plafond dépassé).
  - Modale **Mes alertes** accessible depuis la cloche de notification en haut à droite.

### 5. Statistiques Visuelles
- **Graphique en anneau (Donut Chart)** : Répartition des dépenses par catégorie avec légende détaillée et pourcentages.
- **Graphique hebdomadaire en barres** : Évolution des dépenses sur les 4 semaines du mois (`1–7`, `8–14`, `15–21`, `22–30`).

---

## Architecture du Projet

```text
sama_budget/
├── backend/
│   └── firebase/
│       └── firestore.rules              # Règles de sécurité Cloud Firestore (opérations & budgets isolés par uid)
├── lib/
│   ├── configs/
│   │   ├── router.dart                  # Configuration GoRouter + redirection Auth & Onboarding
│   │   └── theme.dart                   # Palette de couleurs, ombres et typographies (Space Grotesk & Inter)
│   ├── models/
│   │   ├── budget_limit.dart            # Modèle Firestore d'un plafond de budget par catégorie
│   │   ├── budget_status.dart           # Énumération des seuils d'alerte (normal, warning, danger)
│   │   ├── budget_totals.dart           # Modèle immuable des totaux (revenus, dépenses, solde)
│   │   ├── constantes.dart              # Catégories de dépenses/revenus et moyens de paiement
│   │   └── operation.dart               # Modèle Firestore d'une opération financière
│   ├── providers/
│   │   ├── budget_limits_provider.dart  # StreamProvider & Provider des budgets Firestore de l'utilisateur
│   │   └── operations_provider.dart     # StreamProvider des opérations Firestore en temps réel
│   ├── repositories/
│   │   ├── auth_repository.dart         # Dépôt Firebase Authentication (inscription avec username, connexion…)
│   │   ├── budget_repository.dart       # Dépôt Cloud Firestore pour les budgets (users/{uid}/budgets)
│   │   └── operation_repository.dart    # Dépôt Cloud Firestore pour les opérations (users/{uid}/operations)
│   ├── screens/
│   │   ├── onboarding_screen.dart       # Écran de bienvenue en 3 étapes au premier lancement
│   │   ├── login_screen.dart            # Écran de connexion
│   │   ├── signup_screen.dart           # Écran d'inscription avec choix du nom d'utilisateur définitif
│   │   ├── forgot_password_screen.dart  # Écran de réinitialisation du mot de passe
│   │   ├── home_screen.dart             # Tableau de bord principal
│   │   ├── history_screen.dart          # Historique complet avec filtres et recherche
│   │   ├── budgets_screen.dart          # Suivi et paramétrage (Ajout/Modification/Suppression) des budgets
│   │   └── statistics_screen.dart       # Graphiques de répartition et d'évolution hebdomadaire
│   ├── utils/
│   │   ├── budget_calculs.dart          # Fonctions pures de calcul des totaux et statuts de budget
│   │   ├── formatters.dart              # Formatage des montants en FCFA et des dates en français
│   │   └── onboarding_storage.dart      # Persistance multiplateforme (Web/Mobile/Desktop) du premier lancement
│   ├── widgets/                         # Composants UI réutilisables (cartes, modales, graphiques, champs)
│   ├── firebase_options.dart            # Configuration Firebase multiplateforme
│   └── main.dart                        # Point d'entrée de l'application
└── test/
    └── widget_test.dart                 # Tests unitaires de la logique budgétaire
```

---

## Stack Technique

- **Framework UI** : [Flutter](https://flutter.dev/) (Material 3)
- **Gestion d'état** : [flutter_riverpod](https://pub.dev/packages/flutter_riverpod)
- **Navigation** : [go_router](https://pub.dev/packages/go_router)
- **Authentification** : [firebase_auth](https://pub.dev/packages/firebase_auth)
- **Base de données temps réel** : [cloud_firestore](https://pub.dev/packages/cloud_firestore)
- **Typographie** : [google_fonts](https://pub.dev/packages/google_fonts) (*Space Grotesk* & *Inter*)

---

## Sécurité Cloud Firestore

Les données sont strictement isolées par utilisateur authentifié (`request.auth.uid == userId`) dans [`backend/firebase/firestore.rules`](backend/firebase/firestore.rules) :
- `users/{userId}/operations/{operationId}` : Lecture, création, modification et suppression réservées au propriétaire avec validation stricte du schéma (`type`, `category`, `amount > 0`, `label`, `method`, `date`).
- `users/{userId}/budgets/{budgetId}` : Lecture, création, modification et suppression réservées au propriétaire avec validation de la catégorie et du plafond (`limit > 0`).

Pour déployer les règles Firestore :
```bash
firebase deploy --only firestore:rules
```

---

## Installation et Lancement

### Prérequis
- **Flutter SDK** (`^3.13.7`)
- Un projet **Firebase** avec *Authentication (Email/Password)* et *Cloud Firestore* activés.

### Étapes
1. **Cloner le dépôt** :
   ```bash
   git clone -b macky https://github.com/macky-wone/Sama_Budget.git
   cd Sama_Budget
   ```

2. **Installer les dépendances** :
   ```bash
   flutter pub get
   ```

3. **Lancer l'application** :
   ```bash
   # Sur Chrome (Web)
   flutter run -d chrome

   # Sur un appareil ou émulateur Android / iOS / Linux
   flutter run
   ```

4. **Exécuter les tests unitaires** :
   ```bash
   flutter test
   ```
