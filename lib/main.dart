import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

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
          : Center(child: Text(pageSelectionnee == 1 ? 'Panier' : 'Profil')),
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
