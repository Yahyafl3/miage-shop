import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'firebase_options.dart';

Widget imageVetement(Map<String, dynamic> vetement, double taille) {
  final donnees = vetement['imageBytes'];
  final url = (vetement['imageUrl'] ?? '').toString();
  if (donnees is Blob) {
    return Image.memory(
      donnees.bytes,
      width: taille,
      height: taille,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.checkroom),
    );
  }
  if (url.isNotEmpty) {
    return Image.network(
      url,
      width: taille,
      height: taille,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.checkroom),
    );
  }
  return Icon(Icons.checkroom, size: taille);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    // Le fournisseur debug ne fonctionne qu'après autorisation du jeton local.
    const cleRecaptcha = String.fromEnvironment('RECAPTCHA_SITE_KEY');
    if (kIsWeb && !kDebugMode && cleRecaptcha.isEmpty) {
      throw StateError('Définissez RECAPTCHA_SITE_KEY pour le Web hors debug.');
    }
    await FirebaseAppCheck.instance.activate(
      providerWeb: kDebugMode
          ? WebDebugProvider()
          : ReCaptchaEnterpriseProvider(cleRecaptcha),
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIAGE Shop',
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final loginController = TextEditingController();
  final passwordController = TextEditingController();

  String message = '';

  Future<void> seConnecter() async {
    String login = loginController.text.trim();
    String password = passwordController.text;

    if (login.isEmpty || password.isEmpty) {
      setState(() {
        message = 'Veuillez remplir les deux champs.';
      });
      return;
    }

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: login,
        password: password,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AccueilPage()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        message = 'Connexion impossible. Vérifiez vos identifiants.';
      });

      debugPrint('Erreur de connexion : ${e.code}');
    }
  }

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MIAGE Shop')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: loginController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Login (e-mail)'),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 20),
            Text(message, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: seConnecter,
              child: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  int pageSelectionnee = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MIAGE Shop')),
      body: pageSelectionnee == 0
          ? const ListeVetements()
          : pageSelectionnee == 1
          ? const PanierPage()
          : const ProfilPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: pageSelectionnee,
        selectedItemColor: Colors.blue,
        onTap: (index) {
          setState(() {
            pageSelectionnee = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Panier',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class ListeVetements extends StatelessWidget {
  const ListeVetements({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('vetements').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Impossible de charger les vêtements.'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final vetements = snapshot.data!.docs;

        if (vetements.isEmpty) {
          return const Center(child: Text('Aucun vêtement disponible.'));
        }

        return ListView.builder(
          itemCount: vetements.length,
          itemBuilder: (context, index) {
            final vetement = vetements[index].data() as Map<String, dynamic>;

            final titre = vetement['titre'] ?? '';
            final taille = vetement['taille'] ?? '';
            final prix = vetement['prix'] ?? 0;

            return Card(
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          DetailVetementPage(vetement: vetement),
                    ),
                  );
                },
                leading: imageVetement(vetement, 50),
                title: Text(titre.toString()),
                subtitle: Text('Taille : $taille'),
                trailing: Text('$prix DH'),
              ),
            );
          },
        );
      },
    );
  }
}

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final anniversaire = TextEditingController();
  final adresse = TextEditingController();
  final codePostal = TextEditingController();
  final ville = TextEditingController();
  final nouveauMotDePasse = TextEditingController();
  bool chargement = true;
  String message = '';

  @override
  void initState() {
    super.initState();
    chargerProfil();
  }

  Future<void> chargerProfil() async {
    final utilisateur = FirebaseAuth.instance.currentUser;
    if (utilisateur == null) {
      if (mounted) {
        setState(() {
          chargement = false;
          message = 'Veuillez vous connecter.';
        });
      }
      return;
    }
    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(utilisateur.uid)
          .get();
      if (!mounted) return;
      final donnees = document.data() ?? {};
      anniversaire.text = (donnees['anniversaire'] ?? '').toString();
      adresse.text = (donnees['adresse'] ?? '').toString();
      codePostal.text = (donnees['codePostal'] ?? '').toString();
      ville.text = (donnees['ville'] ?? '').toString();
    } catch (e) {
      if (!mounted) return;
      message = 'Impossible de charger le profil.';
    }
    if (mounted) setState(() => chargement = false);
  }

  Future<void> enregistrer() async {
    final utilisateur = FirebaseAuth.instance.currentUser;
    if (utilisateur == null) return;
    setState(() {
      chargement = true;
      message = '';
    });
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(utilisateur.uid)
          .set({
            'anniversaire': anniversaire.text.trim(),
            'adresse': adresse.text.trim(),
            'codePostal': codePostal.text.trim(),
            'ville': ville.text.trim(),
          }, SetOptions(merge: true));
      if (!mounted) return;
      if (nouveauMotDePasse.text.isNotEmpty) {
        try {
          await utilisateur.updatePassword(nouveauMotDePasse.text);
          if (!mounted) return;
          nouveauMotDePasse.clear();
        } on FirebaseAuthException catch (e) {
          if (!mounted) return;
          setState(() {
            message = e.code == 'requires-recent-login'
                ? 'Profil enregistré. Reconnectez-vous pour changer le mot de passe.'
                : 'Profil enregistré, mais le mot de passe n’a pas pu être changé (${e.code}).';
          });
          return;
        }
      }
      if (!mounted) return;
      setState(() => message = 'Profil enregistré.');
    } catch (e) {
      if (mounted) {
        setState(() => message = 'Impossible d’enregistrer le profil.');
      }
    } finally {
      if (mounted) setState(() => chargement = false);
    }
  }

  Future<void> deconnecter() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) setState(() => message = 'Déconnexion impossible.');
    }
  }

  @override
  void dispose() {
    anniversaire.dispose();
    adresse.dispose();
    codePostal.dispose();
    ville.dispose();
    nouveauMotDePasse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (chargement) return const Center(child: CircularProgressIndicator());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Login : ${FirebaseAuth.instance.currentUser?.email ?? ''}'),
          TextField(
            controller: nouveauMotDePasse,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Nouveau mot de passe (facultatif)',
            ),
          ),
          TextField(
            controller: anniversaire,
            decoration: const InputDecoration(
              labelText: 'Anniversaire (JJ/MM/AAAA)',
            ),
          ),
          TextField(
            controller: adresse,
            decoration: const InputDecoration(labelText: 'Adresse'),
          ),
          TextField(
            controller: codePostal,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Code postal'),
          ),
          TextField(
            controller: ville,
            decoration: const InputDecoration(labelText: 'Ville'),
          ),
          const SizedBox(height: 15),
          Text(message),
          ElevatedButton(onPressed: enregistrer, child: const Text('Valider')),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AjouterVetementPage(),
                ),
              );
            },
            child: const Text('Ajouter un vêtement'),
          ),
          ElevatedButton(
            onPressed: deconnecter,
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}

class AjouterVetementPage extends StatefulWidget {
  const AjouterVetementPage({super.key});

  @override
  State<AjouterVetementPage> createState() => _AjouterVetementPageState();
}

class _AjouterVetementPageState extends State<AjouterVetementPage> {
  final titre = TextEditingController();
  final taille = TextEditingController();
  final marque = TextEditingController();
  final prix = TextEditingController();
  Uint8List? image;
  String message = '';
  String? categorie;
  bool analyse = false;
  bool enregistrement = false;

  Future<void> choisirImage() async {
    try {
      final fichier = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (fichier == null) return;
      if (!mounted) return;
      setState(() {
        image = null;
        categorie = null;
        message = '';
      });
      final contenu = await fichier.readAsBytes();
      if (contenu.isEmpty || contenu.length > 500 * 1024) {
        if (mounted) {
          setState(() {
            image = null;
            categorie = null;
            message = 'Choisissez une image de moins de 500 Ko.';
          });
        }
        return;
      }
      final nom = fichier.name.toLowerCase();
      final typeImage =
          fichier.mimeType ??
          (nom.endsWith('.png')
              ? 'image/png'
              : (nom.endsWith('.jpg') || nom.endsWith('.jpeg')
                    ? 'image/jpeg'
                    : ''));
      if (typeImage != 'image/jpeg' && typeImage != 'image/png') {
        if (mounted) {
          setState(() => message = 'Choisissez une image JPEG ou PNG.');
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        image = contenu;
        message = 'Analyse de l’image...';
        categorie = null;
        analyse = true;
      });
      // Gemini choisit une catégorie parmi la liste autorisée, sans saisie libre.
      final modele = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.5-flash-lite',
      );
      final reponse = await modele.generateContent([
        Content.multi([
          TextPart(
            'Observe le vêtement sur cette image. Choisis une seule catégorie parmi : Haut, Pantalon, Short, Jupe, Robe, Veste. Réponds uniquement par le nom de la catégorie. Si tu ne peux pas reconnaître le vêtement, réponds Inconnu.',
          ),
          InlineDataPart(typeImage, contenu),
        ]),
      ]);
      final texte = (reponse.text ?? '').trim().toLowerCase();
      const categories = ['Haut', 'Pantalon', 'Short', 'Jupe', 'Robe', 'Veste'];
      String? resultat;
      for (final valeur in categories) {
        if (valeur.toLowerCase() == texte) {
          resultat = valeur;
          break;
        }
      }
      if (!mounted) return;
      setState(() {
        categorie = resultat;
        analyse = false;
        message = resultat == null
            ? 'Catégorie non reconnue. Essayez une autre image.'
            : 'Catégorie reconnue : $resultat';
      });
    } catch (e) {
      debugPrint('Erreur Gemini : $e');
      if (mounted) {
        setState(() {
          analyse = false;
          categorie = null;
          message = 'Analyse indisponible. Vérifiez la connexion et la configuration App Check, puis réessayez.';
        });
      }
    }
  }

  Future<void> enregistrerVetement() async {
    final utilisateur = FirebaseAuth.instance.currentUser;
    final montant = int.tryParse(prix.text);
    if (utilisateur == null ||
        image == null ||
        categorie == null ||
        titre.text.trim().isEmpty ||
        taille.text.trim().isEmpty ||
        marque.text.trim().isEmpty ||
        titre.text.trim().length > 200 ||
        taille.text.trim().length > 50 ||
        marque.text.trim().length > 100 ||
        montant == null ||
        montant <= 0) {
      setState(
        () => message =
            'Choisissez une image reconnue et remplissez tous les champs.',
      );
      return;
    }
    setState(() {
      enregistrement = true;
      message = 'Enregistrement...';
    });
    try {
      await FirebaseFirestore.instance.collection('vetements').add({
        'titre': titre.text.trim(),
        'categorie': categorie,
        'taille': taille.text.trim(),
        'marque': marque.text.trim(),
        'prix': montant,
        'imageBytes': Blob(image!),
        'userId': utilisateur.uid,
      });
      if (!mounted) return;
      final messager = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messager.showSnackBar(
        const SnackBar(content: Text('Vêtement enregistré.')),
      );
    } catch (e) {
      debugPrint('Erreur enregistrement : $e');
      if (mounted) {
        setState(() => message = 'Impossible d’enregistrer le vêtement.');
      }
    } finally {
      if (mounted) setState(() => enregistrement = false);
    }
  }

  @override
  void dispose() {
    titre.dispose();
    taille.dispose();
    marque.dispose();
    prix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un vêtement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image != null) Image.memory(image!, height: 160),
            ElevatedButton(
              onPressed:
                  analyse ||
                      enregistrement ||
                      (!kIsWeb &&
                          defaultTargetPlatform == TargetPlatform.windows)
                  ? null
                  : choisirImage,
              child: const Text('Choisir une image'),
            ),
            TextField(
              controller: titre,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Catégorie'),
              child: Text(categorie ?? 'En attente de reconnaissance'),
            ),
            TextField(
              controller: taille,
              maxLength: 50,
              decoration: const InputDecoration(labelText: 'Taille'),
            ),
            TextField(
              controller: marque,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Marque'),
            ),
            TextField(
              controller: prix,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Prix'),
            ),
            const SizedBox(height: 16),
            Text(message),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows)
              const Text(
                'La reconnaissance Firebase AI n’est pas disponible sur Windows.',
              ),
            ElevatedButton(
              onPressed: analyse || enregistrement || categorie == null
                  ? null
                  : enregistrerVetement,
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}

class PanierPage extends StatelessWidget {
  const PanierPage({super.key});

  @override
  Widget build(BuildContext context) {
    final utilisateur = FirebaseAuth.instance.currentUser;
    if (utilisateur == null) {
      return const Center(child: Text('Veuillez vous connecter.'));
    }

    final panier = FirebaseFirestore.instance
        .collection('users')
        .doc(utilisateur.uid)
        .collection('panier');

    return StreamBuilder<QuerySnapshot>(
      stream: panier.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Impossible de charger le panier.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final articles = snapshot.data!.docs;
        if (articles.isEmpty) {
          return const Center(child: Text('Votre panier est vide.'));
        }

        double total = 0;
        for (final article in articles) {
          final donnees = article.data() as Map<String, dynamic>;
          final prix = donnees['prix'];
          if (prix is num) total += prix.toDouble();
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];
                  final donnees = article.data() as Map<String, dynamic>;
                  return Card(
                    child: ListTile(
                      leading: imageVetement(donnees, 50),
                      title: Text((donnees['titre'] ?? '').toString()),
                      subtitle: Text(
                        'Taille : ${donnees['taille'] ?? ''} - ${donnees['prix'] ?? 0} DH',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Retirer du panier',
                        onPressed: () async {
                          try {
                            await article.reference.delete();
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Impossible de retirer cet article.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Total : ${total.toStringAsFixed(2)} DH'),
            ),
          ],
        );
      },
    );
  }
}

class DetailVetementPage extends StatelessWidget {
  final Map<String, dynamic> vetement;

  const DetailVetementPage({super.key, required this.vetement});

  Future<void> ajouterAuPanier(BuildContext context) async {
    final utilisateur = FirebaseAuth.instance.currentUser;
    if (utilisateur == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connectez-vous pour continuer.')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(utilisateur.uid)
          .collection('panier')
          .add(vetement);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vêtement ajouté au panier !')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ajouter au panier.')),
      );
      debugPrint('Erreur panier : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text((vetement['titre'] ?? 'Vêtement').toString())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: imageVetement(vetement, 180)),
            const SizedBox(height: 20),
            Text('Titre : ${vetement['titre'] ?? ''}'),
            Text('Catégorie : ${vetement['categorie'] ?? ''}'),
            Text('Taille : ${vetement['taille'] ?? ''}'),
            Text('Marque : ${vetement['marque'] ?? ''}'),
            Text('Prix : ${vetement['prix'] ?? 0} DH'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => ajouterAuPanier(context),
              child: const Text('Ajouter au panier'),
            ),
          ],
        ),
      ),
    );
  }
}
