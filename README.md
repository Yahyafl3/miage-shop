# Atelier Sauge — TP2 MIAGE

Atelier Sauge est une application Flutter de vente de vêtements réalisée pour le TP2 de développement mobile MIAGE. Son interface s'adapte au téléphone et au navigateur.

## Fonctionnement de l'application

Après connexion, l'onglet **Acheter** affiche les vêtements enregistrés dans la collection `vetements` de Cloud Firestore. Chaque carte présente la photo, le titre, la taille et le prix. Un clic ouvre la fiche détaillée, qui permet d'ajouter l'article au panier de l'utilisateur.

L'onglet **Panier** affiche les articles enregistrés pour l'utilisateur connecté, calcule leur total et permet de les retirer. L'onglet **Profil** permet de consulter ou modifier les informations personnelles, de changer le mot de passe, de se déconnecter et d'ouvrir le formulaire d'ajout d'un vêtement.

Pour ajouter une pièce, l'utilisateur choisit une image JPEG ou PNG de **500 Ko maximum**, puis renseigne le titre, la taille, la marque et un prix entier positif. Firebase AI Logic envoie l'image au modèle Gemini qui propose automatiquement une catégorie parmi T-shirt, Chemise, Polo, Pull, Pantalon, Short, Jupe, Robe, Veste, Bonnet et Chaussures. La catégorie n'est pas modifiable. Après validation, les informations et l'image sont enregistrées dans Firestore, puis apparaissent dans la collection. La reconnaissance peut échouer ou se tromper ; dans ce cas, essayer une autre image.

Firebase Authentication gère la connexion. Les profils et paniers sont enregistrés dans `users/{uid}` ; les images des vêtements sont enregistrées sous forme de données binaires dans leurs documents Firestore.

## Installation et lancement

Prérequis : Git, Flutter **3.47.6** (Dart 3.13.5), une connexion Internet et, selon la plateforme, Chrome ou Android Studio avec le SDK Android et un émulateur ou un téléphone connecté. Les configurations Firebase nécessaires à ce projet sont déjà présentes dans le dépôt : le correcteur n'a pas besoin de créer son propre projet Firebase.

Dans un terminal :

```bash
git clone https://github.com/Yahyafl3/miage-shop.git
cd miage-shop
flutter doctor
flutter pub get
flutter devices
```

Pour le Web dans Chrome :

```bash
flutter run -d chrome
```

Pour Android, démarrer un émulateur ou brancher un téléphone avec le débogage USB activé, puis utiliser l'identifiant affiché par `flutter devices` :

```bash
flutter run -d <identifiant-de-l-appareil>
```

La première compilation peut prendre plusieurs minutes. Les commandes `flutter run` ci-dessus utilisent le mode debug décrit plus bas. Les fichiers de configuration Firebase identifient le projet ; ils ne remplacent ni les règles Firestore ni App Check.

### Lancer sur un iPhone

La compilation et l'installation de la version iOS nécessitent **un Mac avec Xcode**, même si le projet a été développé sur Windows. Le projet contient déjà le dossier `ios`, une configuration Firebase iOS et la permission d'accès à la photothèque. Il cible iOS 15 ou une version ultérieure. Cette version n'a pas encore été compilée ni testée sur un iPhone.

1. Sur le Mac, installer Flutter, Xcode et les outils iOS indiqués par `flutter doctor` ; installer CocoaPods si Flutter le demande. Ouvrir Xcode au moins une fois pour terminer sa configuration.
2. Cloner le dépôt, puis exécuter `flutter pub get` et `open ios/Runner.xcworkspace` à la racine du projet.
3. Dans Xcode, ajouter son compte Apple dans les réglages, puis ouvrir **Runner > Signing & Capabilities**, activer la signature automatique et sélectionner son équipe. Un compte Apple gratuit permet le test sur son propre appareil, mais la signature d'une équipe personnelle doit être renouvelée régulièrement.
4. Connecter l'iPhone au Mac, accepter la demande de confiance sur l'iPhone et activer **Réglages > Confidentialité et sécurité > Mode développeur** si nécessaire. Dans le terminal, utiliser `flutter devices`, puis `flutter run -d <identifiant-de-l-iPhone>`.
5. Se connecter, autoriser l'accès aux photos lorsqu'il est demandé, puis tester la liste, le panier, le profil et l'ajout d'une image.

Le bundle ID actuellement configuré est `com.example.miageShop`. La signature Apple peut imposer de choisir un identifiant unique. Dans ce cas, il faut aussi enregistrer cet identifiant dans le projet Firebase et mettre à jour la configuration iOS avec FlutterFire ; ne pas modifier les configurations Android et Web sans les vérifier. Le compte Apple, la signature et l'appareil doivent être configurés sur le Mac du testeur. Aucun mot de passe Apple ni certificat privé ne doit être ajouté au dépôt. Voir les [instructions Flutter pour iOS](https://docs.flutter.dev/platform-integration/ios/setup).

### Essayer sur iPhone sans Mac

Depuis un PC Windows, il est possible d'essayer la **version Web dans Safari**, mais cela ne crée pas une application iOS native. Connecter l'iPhone et le PC au même réseau Wi-Fi privé, puis relever l'adresse IPv4 Wi-Fi du PC avec `ipconfig`. Dans le dossier du projet, lancer :

```bash
flutter run -d web-server --web-hostname <adresse-ip-wifi-du-pc> --web-port 8089
```

Une fois le serveur prêt, ouvrir `http://<adresse-ip-wifi-du-pc>:8089` dans Safari sur l'iPhone. Garder le PC allumé et la commande active. Selon le réseau, le pare-feu ou la configuration Firebase, des étapes supplémentaires peuvent être nécessaires. L'accès se fait en HTTP sur le réseau local : réserver cet essai à un Wi-Fi de confiance et à des comptes de test. Le fonctionnement sur Safari iOS reste à vérifier sur l'appareil.

## Comptes du professeur

Deux comptes dédiés ont été créés et leur connexion a été vérifiée :

| Compte | Identifiant | Mot de passe |
| --- | --- | --- |
| Test 1 | `client1@example.com` | `Atelier2026!` |
| Test 2 | `client2@example.com` | `Atelier2027!` |

Ces comptes sont réservés à la correction du TP et ne contiennent aucun mot de passe personnel. Les deux comptes permettent de tester des profils et paniers distincts ; une modification du mot de passe depuis le profil changera le mot de passe nécessaire à la prochaine connexion.

## Tester l'application

Merci de tester l'application sur **Android** et sur le **Web**, puis sur **iOS** si vous disposez d'un Mac avec Xcode et d'un iPhone. Les commandes de lancement et les limites de chaque plateforme sont indiquées dans les sections Installation et lancement et Plateformes et limites. Les parcours Web et iOS restent à vérifier de bout en bout.

1. Se connecter, ouvrir un vêtement, l'ajouter au panier, vérifier le total puis le supprimer.
2. Dans Profil, modifier un champ et valider ; revenir au profil pour vérifier sa persistance.
3. Dans Profil > Ajouter un vêtement, choisir une photo JPEG ou PNG de **500 Ko maximum**, représentant clairement un seul vêtement. Après analyse, la catégorie est affichée sans possibilité de la modifier.
4. Saisir titre, taille, marque et prix entier positif, puis valider. Dans Acheter, vérifier l'image et les informations, puis le détail et le panier.
5. Essayer une image non reconnue, un fichier trop volumineux et une connexion coupée : l'enregistrement ne doit pas se faire sans catégorie reconnue. L'IA peut se tromper ; essayer une autre photo si nécessaire.

Les images sont stockées dans le document Firestore sous forme de données binaires ; cette solution convient aux petites images du TP, mais augmente les lectures et la taille de la base.

## Plateformes et limites

| Plateforme | État |
| --- | --- |
| Android | L'utilisateur a testé l'application sur émulateur, notamment la reconnaissance et l'ajout d'un vêtement. La vérification des nouvelles catégories reste à préciser. |
| Web | La compilation a réussi. Le parcours complet avec les dernières catégories reste à confirmer. |
| Windows | Dans la configuration actuelle du projet, le choix d'image est désactivé et l'US6 est indisponible. Les autres fonctions restent à vérifier. |
| iOS | La configuration et la permission d'accès aux photos sont présentes. La compilation de l'application native nécessite un Mac avec Xcode et une configuration Apple ; elle n'a pas été vérifiée ici. L'essai dans Safari sur iPhone reste à confirmer. |
