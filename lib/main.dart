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
import 'style.dart';

String nomCategorie(String valeur) => valeur == 'Haut' ? 'Hauts' : valeur;

Widget imageVetement(Map<String, dynamic> vetement, double taille) {
  final donnees = vetement['imageBytes'];
  final url = (vetement['imageUrl'] ?? '').toString();
  if (donnees is Blob) {
    return Image.memory(
      donnees.bytes,
      width: taille,
      height: taille,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const ImageManquante(),
    );
  }
  if (url.isNotEmpty) {
    return Image.network(
      url,
      width: taille,
      height: taille,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const ImageManquante(),
    );
  }
  return const ImageManquante();
}

class ImageManquante extends StatelessWidget {
  const ImageManquante({super.key});
  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: couleurSurface,
    child: Center(
      child: Icon(Icons.checkroom_outlined, size: 42, color: couleurMarron),
    ),
  );
}

class VisuelAccueil extends StatelessWidget {
  const VisuelAccueil({super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage('assets/campagne.png'),
        fit: BoxFit.cover,
        alignment: Alignment.topRight,
      ),
    ),
    child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.center,
          colors: [couleurVert.withValues(alpha: .8), Colors.transparent],
        ),
      ),
      alignment: Alignment.bottomLeft,
      padding: const EdgeInsets.all(48),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LE STYLE AU NATUREL',
            style: TextStyle(
              color: Colors.white,
              letterSpacing: 2.5,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Des pièces qui\nvous ressemblent.',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'serif',
              fontSize: 45,
              height: 1.1,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Un vestiaire pensé pour tous les jours.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    ),
  );
}

class BanniereCollection extends StatelessWidget {
  const BanniereCollection({super.key});
  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.sizeOf(context).width >= 700;
    return SizedBox(
      height: large ? 360 : 260,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/campagne.png',
            fit: BoxFit.cover,
            alignment: Alignment.topRight,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  couleurVert.withValues(alpha: .74),
                  couleurVert.withValues(alpha: .04),
                ],
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: couleurFond.withValues(alpha: .9),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text(
                'ATELIER  /  SAUGE',
                style: TextStyle(
                  color: couleurVert,
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(large ? 44 : 24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'LA SÉLECTION SAUGE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'L’élégance\nau quotidien.',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'serif',
                      fontSize: large ? 46 : 34,
                      height: 1.07,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Des essentiels à porter, à aimer.',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CarteVetement extends StatelessWidget {
  const CarteVetement({super.key, required this.vetement, required this.onTap});
  final Map<String, dynamic> vetement;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  builder: (context, contraintes) =>
                      imageVetement(vetement, contraintes.maxWidth),
                ),
                if ((vetement['categorie'] ?? '').toString().trim().isNotEmpty)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 110),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      color: couleurFond.withValues(alpha: .93),
                      child: Text(
                        nomCategorie(vetement['categorie'].toString()).toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: couleurVert,
                          fontSize: 9,
                          letterSpacing: .8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            (vetement['titre'] ?? 'Vêtement').toString(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: couleurTexte,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Taille ${vetement['taille'] ?? '—'}',
            style: const TextStyle(color: couleurSecondaire, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${vetement['prix'] ?? 0} DH',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: couleurMarron,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.north_east, size: 16, color: couleurVert),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Le mode TP sans jeton est limité au debug et exige App Check non appliqué côté Firebase.
  const appCheckDebug = bool.fromEnvironment('APP_CHECK_DEBUG');
  if ((!kDebugMode || appCheckDebug) &&
      (kIsWeb ||
          defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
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
      title: 'ATELIER SAUGE',
      debugShowCheckedModeBanner: false,
      theme: creerTheme(),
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

  Widget pageConnexionMobile() {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 270,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/campagne.png',
                      fit: BoxFit.cover,
                      alignment: const Alignment(.72, -1),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            couleurVert.withValues(alpha: .35),
                            Colors.transparent,
                            couleurVert.withValues(alpha: .78),
                          ],
                          stops: const [0, .42, 1],
                        ),
                      ),
                    ),
                    const Positioned(
                      top: 24,
                      left: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ATELIER',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'serif',
                              fontSize: 25,
                              letterSpacing: 3,
                              height: 1,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'S A U G E',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      bottom: 24,
                      left: 24,
                      right: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LE VESTIAIRE CONTEMPORAIN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Le style au naturel.',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'serif',
                              fontSize: 27,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ContenuCentre(
                largeur: 480,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'BIENVENUE',
                        style: TextStyle(
                          color: couleurMarron,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Ravi de vous revoir',
                        style: TextStyle(
                          color: couleurTexte,
                          fontFamily: 'serif',
                          fontSize: 28,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Connectez-vous pour retrouver votre sélection.',
                        style: TextStyle(
                          color: couleurSecondaire,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 22),
                      TextField(
                        controller: loginController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Login (e-mail)',
                          prefixIcon: Icon(Icons.mail_outline, size: 20),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline, size: 20),
                        ),
                      ),
                      if (message.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          message,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: seConnecter,
                        child: const Text('Se connecter'),
                      ),
                      const SizedBox(height: 20),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: Color(0xFFE1DDD3))),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'ATELIER SAUGE',
                              style: TextStyle(
                                color: couleurSecondaire,
                                fontSize: 9,
                                letterSpacing: 1.3,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Color(0xFFE1DDD3))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.sizeOf(context).width >= 800;
    if (!large) return pageConnexionMobile();
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            const Expanded(child: VisuelAccueil()),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 40,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'ATELIER',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 38,
                            letterSpacing: 5,
                            height: 1,
                            color: couleurVert,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'SAUGE  /  VESTIAIRE CONTEMPORAIN',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 2,
                            color: couleurMarron,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 75),
                        const TitreSection(
                          surtitre: 'Bienvenue',
                          titre: 'Ravi de vous revoir',
                          description:
                              'Connectez-vous pour retrouver votre sélection.',
                        ),
                        const SizedBox(height: 32),
                        TextField(
                          controller: loginController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Login (e-mail)',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                        ),
                        if (message.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            message,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: seConnecter,
                          child: const Text('Se connecter'),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'DES PIÈCES À AIMER, AU QUOTIDIEN.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: couleurSecondaire,
                            fontSize: 9,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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
    final large = MediaQuery.sizeOf(context).width >= 800;
    final pages = [
      const ListeVetements(),
      const PanierPage(),
      const ProfilPage(),
    ];
    const labels = ['Acheter', 'Panier', 'Profil'];
    const icones = [
      Icons.shopping_bag_outlined,
      Icons.shopping_basket_outlined,
      Icons.person_outline,
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        titleSpacing: large ? 40 : 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ATELIER',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 27,
                letterSpacing: 3,
                height: 1,
                color: couleurVert,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'S A U G E',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: couleurMarron,
              ),
            ),
          ],
        ),
        actions: large
            ? [
                for (var i = 0; i < labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: TextButton.icon(
                      onPressed: () => setState(() => pageSelectionnee = i),
                      icon: Icon(icones[i], size: 19),
                      label: Text(labels[i]),
                      style: TextButton.styleFrom(
                        foregroundColor: pageSelectionnee == i
                            ? couleurVert
                            : couleurSecondaire,
                      ),
                    ),
                  ),
                const SizedBox(width: 32),
              ]
            : null,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE6E1D8)),
        ),
      ),
      body: pages[pageSelectionnee],
      bottomNavigationBar: large
          ? null
          : NavigationBar(
              selectedIndex: pageSelectionnee,
              onDestinationSelected: (index) =>
                  setState(() => pageSelectionnee = index),
              backgroundColor: couleurFond,
              indicatorColor: const Color(0xFFE5E9DF),
              destinations: [
                for (var i = 0; i < labels.length; i++)
                  NavigationDestination(
                    icon: Icon(icones[i]),
                    label: labels[i],
                  ),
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
        return LayoutBuilder(
          builder: (context, contraintes) {
            final large = contraintes.maxWidth >= 800;
            final colonnes = contraintes.maxWidth >= 1000
                ? 4
                : contraintes.maxWidth >= 600
                ? 3
                : 2;
            return SingleChildScrollView(
              child: ContenuCentre(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    large ? 32 : 20,
                    24,
                    large ? 32 : 20,
                    40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BanniereCollection(),
                      const SizedBox(height: 14),
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_outlined,
                            size: 15,
                            color: couleurMarron,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'LE STYLE AU QUOTIDIEN',
                              style: TextStyle(
                                color: couleurMarron,
                                fontSize: 9,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            'ATELIER SAUGE',
                            style: TextStyle(
                              color: couleurSecondaire,
                              fontSize: 9,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: large ? 52 : 36),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: TitreSection(
                              surtitre: 'Le vestiaire Sauge',
                              titre: 'La collection',
                              description:
                                  'Des pièces choisies pour chaque jour.',
                            ),
                          ),
                          Text(
                            '${vetements.length} ARTICLES',
                            style: const TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.2,
                              color: couleurSecondaire,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (vetements.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 35),
                          child: Text('Aucun vêtement disponible.'),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vetements.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: colonnes,
                                crossAxisSpacing: large ? 20 : 12,
                                mainAxisSpacing: 24,
                                childAspectRatio: .59,
                              ),
                          itemBuilder: (context, index) {
                            final vetement =
                                vetements[index].data() as Map<String, dynamic>;
                            return CarteVetement(
                              vetement: vetement,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DetailVetementPage(vetement: vetement),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: ContenuCentre(
        largeur: 650,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitreSection(
              surtitre: 'Votre espace',
              titre: 'Mon profil',
              description:
                  'Retrouvez et modifiez vos informations personnelles.',
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(18),
              color: couleurSurface,
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: couleurVert,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.person_outline),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MON COMPTE',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.4,
                            color: couleurMarron,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          FirebaseAuth.instance.currentUser?.email ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: nouveauMotDePasse,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Nouveau mot de passe (facultatif)',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: anniversaire,
              decoration: const InputDecoration(
                labelText: 'Anniversaire (JJ/MM/AAAA)',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: adresse,
              decoration: const InputDecoration(labelText: 'Adresse'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: codePostal,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Code postal'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ville,
              decoration: const InputDecoration(labelText: 'Ville'),
            ),
            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(message),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: enregistrer,
              child: const Text('Valider'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AjouterVetementPage()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un vêtement'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 54),
                foregroundColor: couleurVert,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: deconnecter,
              child: const Text('Se déconnecter'),
            ),
          ],
        ),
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
            'Observe le vêtement sur cette image. Choisis une seule catégorie parmi : T-shirt, Chemise, Polo, Pull, Pantalon, Short, Jupe, Robe, Veste, Bonnet, Chaussures. Réponds uniquement par le nom de la catégorie. Si tu ne peux pas reconnaître le vêtement, réponds Inconnu.',
          ),
          InlineDataPart(typeImage, contenu),
        ]),
      ]);
      final texte = (reponse.text ?? '').trim().toLowerCase();
      const categories = ['T-shirt', 'Chemise', 'Polo', 'Pull', 'Pantalon', 'Short', 'Jupe', 'Robe', 'Veste', 'Bonnet', 'Chaussures'];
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
            : 'Catégorie reconnue : ${nomCategorie(resultat)}';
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
    final indisponible =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un vêtement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ContenuCentre(
          largeur: 650,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TitreSection(
                surtitre: 'Votre vestiaire',
                titre: 'Ajouter une pièce',
                description:
                    'Choisissez une photo, puis complétez les informations.',
              ),
              const SizedBox(height: 28),
              Container(
                height: 220,
                color: couleurSurface,
                child: image != null
                    ? Image.memory(image!, fit: BoxFit.contain)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 34,
                            color: couleurMarron,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'AJOUTER UNE PHOTO',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.3,
                              color: couleurMarron,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'JPEG ou PNG · 500 Ko maximum',
                            style: TextStyle(
                              fontSize: 12,
                              color: couleurSecondaire,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: analyse || enregistrement || indisponible
                    ? null
                    : choisirImage,
                icon: const Icon(Icons.upload_outlined),
                label: const Text('Choisir une image'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  foregroundColor: couleurVert,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'INFORMATIONS DE LA PIÈCE',
                style: TextStyle(
                  color: couleurMarron,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titre,
                maxLength: 200,
                decoration: const InputDecoration(labelText: 'Titre'),
              ),
              const SizedBox(height: 8),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  suffixIcon: Icon(Icons.auto_awesome_outlined, size: 18),
                ),
                child: Text(
                  categorie == null
                      ? 'En attente de reconnaissance'
                      : nomCategorie(categorie!),
                  style: const TextStyle(color: couleurSecondaire),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: taille,
                maxLength: 50,
                decoration: const InputDecoration(labelText: 'Taille'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: marque,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Marque'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: prix,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Prix',
                  suffixText: 'DH',
                ),
              ),
              if (message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: couleurSurface,
                      border: Border(
                        left: BorderSide(
                          color: categorie != null
                              ? couleurVert
                              : couleurMarron,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (analyse) ...[
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            message,
                            style: const TextStyle(
                              color: couleurTexte,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (indisponible)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text(
                    'La reconnaissance Firebase AI n’est pas disponible sur Windows.',
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: analyse || enregistrement || categorie == null
                    ? null
                    : enregistrerVetement,
                child: Text(enregistrement ? 'Enregistrement...' : 'Valider'),
              ),
            ],
          ),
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
        double total = 0;
        for (final article in articles) {
          final prix = (article.data() as Map<String, dynamic>)['prix'];
          if (prix is num) total += prix.toDouble();
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          child: ContenuCentre(
            largeur: 850,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TitreSection(
                  surtitre: 'Votre sélection',
                  titre: 'Mon panier',
                  description:
                      '${articles.length} article(s) dans votre panier.',
                ),
                const SizedBox(height: 30),
                if (articles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_basket_outlined,
                          size: 42,
                          color: couleurMarron,
                        ),
                        SizedBox(height: 14),
                        Text('Votre panier est vide.'),
                      ],
                    ),
                  ),
                for (final article in articles) ...[
                  Builder(
                    builder: (context) {
                      final donnees = article.data() as Map<String, dynamic>;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 88,
                              height: 108,
                              child: imageVetement(donnees, 108),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    (donnees['titre'] ?? 'Vêtement').toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Taille : ${donnees['taille'] ?? ''}',
                                    style: const TextStyle(
                                      color: couleurSecondaire,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${donnees['prix'] ?? 0} DH',
                                    style: const TextStyle(
                                      color: couleurMarron,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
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
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(color: Color(0xFFE6E1D8)),
                ],
                if (articles.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL',
                        style: TextStyle(
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${total.toStringAsFixed(2)} DH',
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 24,
                          color: couleurVert,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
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
    final titre = (vetement['titre'] ?? 'Vêtement').toString();
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du vêtement')),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final large = contraintes.maxWidth >= 700;
          final photo = AspectRatio(
            aspectRatio: .85,
            child: imageVetement(vetement, double.infinity),
          );
          final informations = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'LA SÉLECTION SAUGE',
                style: TextStyle(
                  color: couleurMarron,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                titre,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 34,
                  color: couleurTexte,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${vetement['prix'] ?? 0} DH',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: couleurMarron,
                ),
              ),
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 6),
              const Text(
                'DÉTAILS DE LA PIÈCE',
                style: TextStyle(
                  color: couleurMarron,
                  fontSize: 10,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              LigneInformation(
                libelle: 'Catégorie',
                valeur: nomCategorie('${vetement['categorie'] ?? ''}'),
              ),
              const Divider(height: 1),
              LigneInformation(
                libelle: 'Taille',
                valeur: '${vetement['taille'] ?? ''}',
              ),
              const Divider(height: 1),
              LigneInformation(
                libelle: 'Marque',
                valeur: '${vetement['marque'] ?? ''}',
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () => ajouterAuPanier(context),
                icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                label: const Text('Ajouter au panier'),
              ),
            ],
          );
          return SingleChildScrollView(
            padding: EdgeInsets.all(large ? 40 : 20),
            child: ContenuCentre(
              largeur: 1000,
              child: large
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: photo),
                        const SizedBox(width: 50),
                        Expanded(child: informations),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        photo,
                        const SizedBox(height: 28),
                        informations,
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
