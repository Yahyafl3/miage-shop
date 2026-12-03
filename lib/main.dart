import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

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
            final imageUrl = vetement['imageUrl'] ?? '';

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
                leading: imageUrl.toString().isEmpty
                    ? const Icon(Icons.checkroom, size: 40)
                    : Image.network(
                        imageUrl.toString(),
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.checkroom, size: 40);
                        },
                      ),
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
      if (mounted)
        setState(() {
          chargement = false;
          message = 'Veuillez vous connecter.';
        });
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
      if (mounted)
        setState(() => message = 'Impossible d’enregistrer le profil.');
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
            onPressed: deconnecter,
            child: const Text('Se déconnecter'),
          ),
        ],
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
                  final imageUrl = (donnees['imageUrl'] ?? '').toString();
                  return Card(
                    child: ListTile(
                      leading: imageUrl.isEmpty
                          ? const Icon(Icons.checkroom, size: 40)
                          : Image.network(
                              imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.checkroom, size: 40),
                            ),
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
    final imageUrl = (vetement['imageUrl'] ?? '').toString();
    return Scaffold(
      appBar: AppBar(title: Text((vetement['titre'] ?? 'Vêtement').toString())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: imageUrl.isEmpty
                  ? const Icon(Icons.checkroom, size: 100)
                  : Image.network(
                      imageUrl,
                      height: 180,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.checkroom, size: 100),
                    ),
            ),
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
