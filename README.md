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

1. Se connecter, ouvrir un vêtement, l'ajouter au panier, vérifier le total puis le supprimer.
2. Dans Profil, modifier un champ et valider ; revenir au profil pour vérifier sa persistance.
3. Dans Profil > Ajouter un vêtement, choisir une photo JPEG ou PNG de **500 Ko maximum**, représentant clairement un seul vêtement. Après analyse, la catégorie est affichée sans possibilité de la modifier.
4. Saisir titre, taille, marque et prix entier positif, puis valider. Dans Acheter, vérifier l'image et les informations, puis le détail et le panier.
5. Essayer une image non reconnue, un fichier trop volumineux et une connexion coupée : l'enregistrement ne doit pas se faire sans catégorie reconnue. L'IA peut se tromper ; essayer une autre photo si nécessaire.

Les images sont stockées dans le document Firestore sous forme de données binaires ; cette solution convient aux petites images du TP, mais augmente les lectures et la taille de la base.

## App Check et test de l'IA

Pour ce TP, `flutter run` lance le mode debug **sans initialiser App Check**. Il ne nécessite donc pas de jeton si App Check est également en mode « Non appliquée » pour Firebase AI Logic dans le projet Firebase. Cette configuration réduit la protection de l'API contre les abus ; elle est temporaire et destinée uniquement à la correction. Selon Firebase, App Check sera automatiquement réappliqué le 21 janvier 2027 ; les requêtes sans jeton pourront alors être refusées. Certains modèles ou projets peuvent aussi exiger un jeton plus tôt.

Pour tester au contraire avec App Check activé, lancer `flutter run --dart-define=APP_CHECK_DEBUG=true` (ajouter `-d chrome` pour le Web). Chaque appareil ou navigateur obtient son propre jeton : il autorise un environnement non attesté et doit rester privé. Il ne faut ni le mettre dans Git, ni le transmettre dans des journaux publics. Un administrateur Firebase doit l'enregistrer, puis le révoquer après l'évaluation.

1. Le professeur lance l'application en mode debug et essaie de choisir une image.
2. Sur Android, récupérer le jeton dans Logcat (`DebugAppCheckProvider`) ; sur Web, ouvrir les outils de développement du navigateur et rechercher `AppCheck debug token` dans la console. Sur iOS, activer `-FIRDebugEnabled` dans les arguments du schéma Xcode et consulter la console Xcode.
3. Transmettre ce jeton à l'administrateur du projet **par un canal privé**. Dans Firebase Console > App Check > Apps, celui-ci choisit l'application correspondant à la plateforme > menu ⋮ > Manage debug tokens, puis ajoute le jeton. Relancer et réessayer l'image. Répéter pour chaque appareil ou navigateur ; supprimer les jetons après les tests.

En cas d'échec, vérifier le projet et l'application Firebase choisis, l'activation de Firebase AI Logic et de l'API Gemini, l'accès réseau, les quotas et les journaux. Après le TP, réappliquer App Check pour Firebase AI Logic et utiliser les fournisseurs adaptés. [Documentation officielle du mode debug](https://firebase.google.com/docs/app-check/flutter/debug-provider).

Hors debug, Android utilise Play Integrity, iOS App Attest avec repli DeviceCheck et Web reCAPTCHA Enterprise. Ces fournisseurs exigent leur enregistrement et leur configuration dans App Check. Pour le Web, fournir la **clé de site publique** reCAPTCHA Enterprise par `--dart-define=RECAPTCHA_SITE_KEY=...` et enregistrer le domaine servi ; ne pas utiliser de clé secrète. Pour une application Android distribuée hors Play Store, les exigences Play Integrity doivent être adaptées à la distribution. iOS exige les droits et la configuration Apple adaptés. Ces parcours hors debug n'ont pas été validés. [Configuration App Check Flutter](https://firebase.google.com/docs/app-check/flutter/default-providers).

## Règles Firestore

Le fichier `firestore.rules` est une **proposition locale**, non publiée. Les règles actuellement publiées autorisent déjà la lecture des vêtements aux utilisateurs connectés, la création avec leur propre `userId`, ainsi que l'accès de chacun à son profil et à son panier. La proposition ajoute une validation des champs et interdit aussi la modification et la suppression des vêtements. Sa syntaxe a été vérifiée par Firebase, mais son comportement complet reste à tester. Les règles ne peuvent pas prouver que la catégorie vient de Gemini : un client modifié peut envoyer une catégorie autorisée. Les données du panier restent modifiables par leur propriétaire ; cette solution est destinée au TP, sans paiement.

Avant toute publication, l'administrateur doit comparer ces règles aux règles actuelles dans Firebase Console > Firestore Database > Rules, vérifier les autres usages éventuels du projet partagé et les tester dans l'émulateur ou le simulateur de règles. Si elles conviennent, copier leur contenu dans cet écran et cliquer sur Publier. Cette opération remplace les règles de la base ; elle n'a pas été effectuée ici.

## Plateformes et limites

| Plateforme | État |
| --- | --- |
| Android | Le parcours US6 a été réalisé sur l'émulateur avec un jeton debug autorisé ; le nouveau mode sans jeton reste à tester sur Android. |
| Web | Compilation réussie ; le nouveau mode sans jeton reste à tester de bout en bout. |
| Windows | Firebase AI Logic ne dispose pas ici de plugin Windows ; choix d'image désactivé et US6 indisponible. Les autres fonctions doivent être vérifiées. |
| iOS | Configuration et permission photos présentes, mais compilation et tests nécessitent un Mac, Xcode et une configuration Apple ; non vérifiés ici. |

Ne pas considérer une compilation ou un test isolé comme validation du parcours complet. Aucun site ni projet n'est publié par ces instructions.

Les deux comptes ont été connectés à Firebase et un document Firestore temporaire contenant une image a été écrit, relu avec le second compte, puis supprimé. Ce test utilise l'API Firestore directement : il ne valide ni l'interface, ni Gemini, ni l'affichage de l'image dans l'application.
