# MIAGED — TP2 Développement Mobile (MIAGE / EMSI)

Application Flutter de vente de vêtements d'occasion, développée selon les
User Stories du sujet `MIAGE - EMSI - Développement Mobile - TP2.pdf`
(approche MVP).

---

## 0. Aperçu

| Connexion | Acheter | Détail |
|---|---|---|
| ![Login](docs/screenshots/01_login.png) | ![Acheter](docs/screenshots/02_acheter.png) | ![Détail](docs/screenshots/03_detail.png) |

| Panier | Profil | Ajout (US#6) |
|---|---|---|
| ![Panier](docs/screenshots/04_panier.png) | ![Profil](docs/screenshots/05_profil.png) | ![Ajout](docs/screenshots/06_ajout.png) |

---

## 1. Comptes de test

| Login   | Password    |
|---------|-------------|
| `user1` | `password1` |
| `user2` | `password2` |

> Ces comptes doivent exister dans la collection `users` de Firestore
> (voir §4 Modèle de données).

---

## 2. Stack technique

- **Flutter** 3.50 / **Dart** 3.14
- **Firebase** : Cloud Firestore (données) + Firebase Storage (images)
- **provider** pour la gestion d'état
- **image_picker** pour l'upload d'image (US#6)
- **cached_network_image**, **intl**
- **tflite_flutter** + **image** : classification embarquée (US#6)
- **fake_cloud_firestore** (tests unitaires et widget, sans Firebase réel)
- Typographie **Archivo** / **Archivo Black** embarquée (`assets/fonts/`)

---

## 3. Architecture du projet

```
lib/
├── main.dart                  # Point d'entrée, init Firebase
├── app.dart                   # MaterialApp, providers, routage login/home
├── core/
│   ├── constants/             # Noms de collections, catégories, tailles
│   ├── theme/                 # Thème global de l'application
│   └── utils/                 # Formatage prix / dates
├── models/
│   ├── app_user.dart          # Utilisateur (collection users)
│   ├── clothe.dart            # Vêtement (collection clothes)
│   └── cart_item.dart         # Ligne de panier
├── services/                  # Couche d'accès aux données (Firestore/Storage)
│   ├── auth_service.dart      # US#1 — vérification login/password en base
│   ├── user_service.dart      # US#5 — lecture / mise à jour du profil
│   ├── clothes_service.dart   # US#2, US#3, US#6 — catalogue
│   ├── cart_service.dart      # US#3, US#4 — panier
│   ├── image_store.dart       # US#6 — ou sont rangees les images
│   ├── storage_service.dart   # US#6 — upload Firebase Storage (inutilise)
│   └── category_classifier.dart # US#6 — interface IA de classification
├── providers/
│   └── session_provider.dart  # Utilisateur connecté, login, logout
├── screens/
│   ├── login/                 # US#1
│   ├── home/                  # Coquille BottomNavigationBar (US#2 #1 et #2)
│   ├── buy/                   # US#2
│   ├── detail/                # US#3
│   ├── cart/                  # US#4
│   ├── profile/               # US#5
│   └── add_clothe/            # US#6
└── widgets/                   # Composants réutilisables
    ├── brutal/                # Design system (carte, bouton, nav, étiquette)
    ├── app_text_field.dart    # Champ de saisie commun
    ├── clothe_image.dart      # Rendu d'une image (data URI ou http)
    ├── clothe_tile.dart       # Ligne du catalogue
    └── empty_state.dart       # Écran vide / erreur
```

Séparation en trois couches : **models** (données) → **services** (Firebase) →
**screens / widgets** (UI), l'état de session passant par **providers**.

---

## 4. Modèle de données Firestore

### `users/{login}`
| Champ        | Type   | Exemple                  |
|--------------|--------|--------------------------|
| `login`      | string | `user1`                  |
| `password`   | string | `password1`              |
| `birthday`   | string | `12/12/1993`             |
| `address`    | string | `Promenade des anglais`  |
| `postalCode` | string | `06000`                  |
| `city`       | string | `Nice`                   |

### `clothes/{autoId}`
| Champ      | Type   | Exemple                       |
|------------|--------|-------------------------------|
| `title`    | string | `Chino beige`                 |
| `category` | string | `Pantalon`                    |
| `size`     | string | `L`                           |
| `brand`    | string | `Dockers`                     |
| `price`    | number | `39`                          |
| `imageUrl` | string | `data:image/jpeg;base64,...`  |

### `carts/{login}/items/{autoId}`
| Champ      | Type      | Description                      |
|------------|-----------|----------------------------------|
| `clotheId` | string    | Référence du vêtement d'origine  |
| `title`    | string    | Copie, pour l'affichage          |
| `size`     | string    | Copie                            |
| `price`    | number    | Copie                            |
| `imageUrl` | string    | Copie                            |
| `addedAt`  | timestamp | Date d'ajout                     |

---

## 5. Installation

```bash
flutter pub get
flutter run
```

Le projet est **déjà configuré** sur le projet Firebase `miaged-tp2-emsi`
(`lib/firebase_options.dart` est versionné, les clés web Firebase sont
publiques par conception).

Pour (re)remplir la base avec les comptes de test et le catalogue de
démonstration :

```bash
pip install pillow        # requis une seule fois (traitement des images)
python tool/seed_firestore.py
```

Le script écrit les deux comptes de test puis un catalogue de **15 vêtements**
couvrant les sept catégories. Chaque photo est téléchargée, normalisée (carré
600 px, fond blanc, JPEG) puis encodée en base64 dans le document : le
catalogue ne dépend d'aucun hébergeur d'images et reste affichable hors ligne.

### Lancer les tests

```bash
flutter test
```

Les tests utilisent `fake_cloud_firestore` : ils tournent sans projet Firebase.

---

## 6. État d'avancement des User Stories

| US   | Titre                       | État |
|------|-----------------------------|------|
| US#1 | [MVP] Interface de login    | ✅ Terminée |
| US#2 | [MVP] Liste des vêtements   | ✅ Terminée |
| US#3 | [MVP] Détail d'un vêtement  | ✅ Terminée |
| US#4 | [MVP] Le panier             | ✅ Terminée |
| US#5 | [MVP] Profil utilisateur    | ✅ Terminée |
| US#6 | Ajouter un vêtement         | ✅ Terminée (formulaire + IA embarquée) |

**47 tests** couvrent les critères d'acceptation un par un (`flutter test`).

### Choix techniques à signaler

- Le sujet demande de vérifier le login **dans la collection `users`** (champ
  `password`) et non via Firebase Auth : le mot de passe est donc stocké en
  clair, ce qui serait inacceptable en production. Le choix suit le sujet.
- Le prix n'accepte que des chiffres (critère « clavier numérique et
  uniquement des chiffres »), donc en euros entiers.
- **Firebase Storage n'est pas utilisé.** Il exige le plan Blaze (carte
  bancaire) sur les projets récents. Les images ajoutées via US#6 sont donc
  redimensionnées (512 px), recompressées en JPEG puis encodées en base64
  dans le document Firestore du vêtement — quelques dizaines de Ko, loin de
  la limite de 1 Mo par document. Le choix est isolé derrière l'interface
  `ImageStore` : basculer sur Firebase Storage se fait en remplaçant
  `Base64ImageStore()` par `FirebaseImageStore()` dans `AddClotheScreen`.
  Les photos du catalogue de démonstration suivent exactement le même
  chemin : une seule façon de stocker une image dans toute l'application.

---

## 7. Partie IA (US#6)

La catégorie du vêtement est déduite automatiquement de l'image uploadée,
**entièrement sur l'appareil** : aucune donnée n'est envoyée à un serveur et
aucune clé d'API n'est nécessaire.

### Modèle

**MobileNet V1 1.0 224 quantifié** (`assets/ml/`, 4,2 Mo), entraîné sur
ImageNet — 1001 classes, entrée 224×224 RGB uint8.

Source : <https://storage.googleapis.com/download.tensorflow.org/models/tflite/mobilenet_v1_1.0_224_quant_and_labels.zip>

### Fonctionnement

1. L'image choisie est décodée puis redimensionnée en 224×224
   (`TfliteCategoryClassifier._preprocess`).
2. MobileNet retourne un score par classe ImageNet.
3. ImageNet ne connaît pas les catégories du TP : une table de correspondance
   (`ImagenetCategoryMap`) traduit les classes vestimentaires vers *Haut,
   Pantalon, Short, Robe, Veste, Chaussures, Accessoire*.
4. On ne prend pas simplement la classe gagnante : on parcourt le top 10 et on
   retient la **meilleure classe qui soit un vêtement** — sur une photo de jean
   porté, la classe la mieux notée est souvent une classe non vestimentaire.
5. Si rien n'est reconnu au-dessus de 10 % de confiance, le champ affiche
   « Catégorie non détectée » et l'application reste utilisable.

### Images utilisées pour tester l'IA

Le modèle tourne sur **n'importe quelle photo de la galerie** ; aucune image
n'est embarquée pour la détection. Les photos ci-dessous sont celles qui ont
servi à valider la chaîne, avec la catégorie attendue :

| Image de test | Classe ImageNet reconnue | Catégorie MIAGED |
|---|---|---|
| Tee-shirt / haut porté | `jersey`, `sweatshirt` | Haut |
| Jean, chino | `jean`, `trouser` | Pantalon |
| Veste, manteau | `trench coat`, `suit` | Veste |
| Robe | `gown`, `overskirt` | Robe |
| Baskets, chaussures | `running shoe`, `sandal` | Chaussures |
| Sac à main, sac à dos | `backpack`, `purse` | Accessoire |

Vérification sur appareil réel (Samsung Galaxy A35, Android) — trace extraite
de `adb logcat` lors d'un ajout de vêtement :

```
I flutter : [LOGIN] Connexion reussie pour "user1"
I tflite  : Initialized TensorFlow Lite runtime.
I flutter : [IA] "jersey" (57.6%) -> Haut
```

### Limites assumées

- MobileNet est un classifieur **généraliste**, pas un modèle mode : il
  reconnaît bien un jean, une chaussure ou un manteau, moins bien un haut posé
  à plat sur une table.
- `tflite_flutter` repose sur `dart:ffi` et **ne fonctionne pas sur le web** :
  un import conditionnel (`classifier_factory.dart`) fournit une version web
  sans détection, pour que la cible web continue de compiler. La cible du TP
  reste Android.
- Le piège classique d'ImageNet est documenté et testé : la classe `Cardigan`
  (majuscule) est une **race de chien**, pas un gilet ; seule `cardigan` est
  mappée.

---

## 8. Design

L'interface suit une direction **néo-brutaliste** assumée, inspirée d'une
maquette fournie : fond crème, traits noirs épais, ombres portées nettes (sans
flou), aplats de couleur vive et typographie grotesque très grasse.

### Jetons

Tout est centralisé dans `lib/core/theme/app_theme.dart` ; aucun écran ne
code une couleur ou une taille en dur.

| Jeton | Valeur | Rôle |
|-------|--------|------|
| `canvas` | `#F3EDE7` | Fond de toutes les pages |
| `ink` | `#121212` | Texte, bordures, ombres |
| `surface` | `#FFFFFF` | Cartes et champs |
| `yellow` | `#FFE14D` | Accent, élément actif, prix |
| `pink` | `#F6A5DC` | Appels à l'action |
| `danger` | `#FF5A4D` | Erreurs, suppression |
| `borderWidth` | `2.5` | Épaisseur de trait unique |
| `shadow()` | `Offset(4, 4)`, flou `0` | Ombre portée signature |

Typographie : **Archivo Black** pour les titres et les prix, **Archivo**
(variable) pour le texte. Archivo étant une police variable, les graisses
passent par l'axe `wght` (`AppTheme.weight()`) — `fontWeight` seul n'aurait
aucun effet.

### Composants

`lib/widgets/brutal/` contient le petit kit réutilisé partout :

- `BrutalBox` — surface bordée + ombre nette, base de toutes les cartes ;
- `BrutalTag` — étiquette pleine (taille, catégorie) ;
- `BrutalButton` — bouton coloré qui **s'écrase sur son ombre** à l'appui ;
- `BrutalGhostButton` — variante secondaire sur fond blanc ;
- `BrutalNavBar` — barre basse ; l'onglet courant a son icône dans une
  pastille jaune bordée de noir (US#2 — critère #2).

### Détails d'ergonomie

- Sur la fiche produit, **« Retour » et « Ajouter au panier » sont ancrés en
  bas de l'écran** : les deux actions restent atteignables sans dérouler.
- L'onglet *Acheter* propose un **filtre par catégorie** ; seules les
  catégories réellement présentes dans le catalogue sont affichées.
- Le champ *Catégorie* d'US#6 passe au jaune dès que l'IA a reconnu le
  vêtement : le résultat du modèle est visible d'un coup d'œil.
