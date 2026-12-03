# MIAGE Shop — TP2

Application Flutter : connexion, liste et détail des vêtements, panier, profil et ajout d'un vêtement avec reconnaissance de catégorie par Firebase AI Logic.

## Installation et lancement

Installer Flutter **3.47.6** (Dart 3.13.5), Android Studio et le SDK Android, ou Chrome pour le Web. Depuis le dossier cloné :

```bash
flutter doctor
flutter pub get
flutter run -d chrome
# ou : flutter run -d <identifiant Android indiqué par flutter devices>
```

Internet et un accès au projet Firebase configuré sont nécessaires. Les fichiers de configuration Firebase identifient le projet ; ils ne remplacent ni les règles Firestore ni App Check. Ne pas enregistrer de jeton App Check dans Git.

## Comptes du professeur

**À préparer avant le rendu** : créer deux comptes dédiés dans Firebase Authentication > Users, avec connexion par e-mail/mot de passe activée. Communiquer leurs identifiants et mots de passe au professeur par un canal privé. Aucun compte ni mot de passe n'a été créé ou vérifié dans ce dépôt. Ne pas utiliser de mot de passe personnel. Le professeur peut modifier le mot de passe d'un compte depuis son profil ; utiliser des comptes distincts pour éviter de se bloquer.

## Tester l'application

1. Se connecter, ouvrir un vêtement, l'ajouter au panier, vérifier le total puis le supprimer.
2. Dans Profil, modifier un champ et valider ; revenir au profil pour vérifier sa persistance.
3. Dans Profil > Ajouter un vêtement, choisir une photo JPEG ou PNG de **500 Ko maximum**, représentant clairement un seul vêtement. Après analyse, la catégorie est affichée sans possibilité de la modifier.
4. Saisir titre, taille, marque et prix entier positif, puis valider. Dans Acheter, vérifier l'image et les informations, puis le détail et le panier.
5. Essayer une image non reconnue, un fichier trop volumineux et une connexion coupée : l'enregistrement ne doit pas se faire sans catégorie reconnue. L'IA peut se tromper ; essayer une autre photo si nécessaire.

Les images sont stockées dans le document Firestore sous forme de données binaires ; cette solution convient aux petites images du TP, mais augmente les lectures et la taille de la base.

## App Check et test de l'IA

Le mode debug utilise le fournisseur App Check de débogage. Chaque appareil ou navigateur obtient son propre jeton : il autorise un environnement non attesté et doit rester privé. Il ne faut ni le mettre dans Git, ni le transmettre dans des journaux publics. Un administrateur Firebase doit l'enregistrer, puis le révoquer après l'évaluation.

1. Le professeur lance l'application en mode debug et essaie de choisir une image.
2. Sur Android, récupérer le jeton dans Logcat (`DebugAppCheckProvider`) ; sur Web, ouvrir les outils de développement du navigateur et rechercher `AppCheck debug token` dans la console. Sur iOS, activer `-FIRDebugEnabled` dans les arguments du schéma Xcode et consulter la console Xcode.
3. Transmettre ce jeton à l'administrateur du projet **par un canal privé**. Dans Firebase Console > App Check > Apps, celui-ci choisit l'application correspondant à la plateforme > menu ⋮ > Manage debug tokens, puis ajoute le jeton. Relancer et réessayer l'image. Répéter pour chaque appareil ou navigateur ; supprimer les jetons après les tests.

En cas d'échec, vérifier le projet et l'application Firebase choisis, l'activation de Firebase AI Logic et de l'API Gemini, l'accès réseau, les quotas et les journaux. Garder l'application d'App Check activée pour Firebase AI Logic. [Documentation officielle du mode debug](https://firebase.google.com/docs/app-check/flutter/debug-provider).

Hors debug, Android utilise Play Integrity, iOS App Attest avec repli DeviceCheck et Web reCAPTCHA Enterprise. Ces fournisseurs exigent leur enregistrement et leur configuration dans App Check. Pour le Web, fournir la **clé de site publique** reCAPTCHA Enterprise par `--dart-define=RECAPTCHA_SITE_KEY=...` et enregistrer le domaine servi ; ne pas utiliser de clé secrète. Pour une application Android distribuée hors Play Store, les exigences Play Integrity doivent être adaptées à la distribution ; le mode debug autorisé reste le parcours prévu pour ce TP. iOS exige les droits et la configuration Apple adaptés. Ces parcours hors debug n'ont pas été validés. [Configuration App Check Flutter](https://firebase.google.com/docs/app-check/flutter/default-providers).

## Règles Firestore

Le fichier `firestore.rules` est une **proposition locale**, pas une preuve des règles actuellement publiées. Il autorise les utilisateurs authentifiés à lire les vêtements et à en créer avec les champs attendus ; chaque utilisateur accède à son profil et à son panier. Il interdit la modification et la suppression des vêtements. Les règles ne peuvent pas prouver que la catégorie vient de Gemini : un client modifié peut envoyer une catégorie autorisée. Les données du panier restent modifiables par leur propriétaire ; cette solution est destinée au TP, sans paiement.

Avant toute publication, l'administrateur doit comparer ces règles aux règles actuelles dans Firebase Console > Firestore Database > Rules, vérifier les autres usages éventuels du projet partagé et les tester dans l'émulateur ou le simulateur de règles. Si elles conviennent, copier leur contenu dans cet écran et cliquer sur Publier. Cette opération remplace les règles de la base ; elle n'a pas été effectuée ici.

## Plateformes et limites

| Plateforme | État |
| --- | --- |
| Android | L'application a été essayée précédemment sur émulateur pour connexion, liste, panier et profil ; le parcours complet US6 avec App Check reste à valider. |
| Web | Configuration présente ; test complet avec compte et jeton autorisé nécessaire. |
| Windows | Firebase AI Logic ne dispose pas ici de plugin Windows ; choix d'image désactivé et US6 indisponible. Les autres fonctions doivent être vérifiées. |
| iOS | Configuration et permission photos présentes, mais compilation et tests nécessitent un Mac, Xcode et une configuration Apple ; non vérifiés ici. |

Ne pas considérer une compilation ou un test isolé comme validation du parcours complet. Aucun site ni projet n'est publié par ces instructions.
