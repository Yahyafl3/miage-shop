import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:miage_shop/main.dart';

void main() {
  testWidgets('La connexion vérifie les champs vides', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Login (e-mail)'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text('Veuillez remplir les deux champs.'), findsOneWidget);
  });

  testWidgets('Le formulaire attend une catégorie reconnue', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AjouterVetementPage()));
    expect(find.text('En attente de reconnaissance'), findsOneWidget);
    final bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Valider'),
    );
    expect(bouton.onPressed, isNull);
  });

  for (final dimensions in [
    const Size(320, 568),
    const Size(360, 800),
    const Size(1280, 800),
  ]) {
    final largeur = dimensions.width;
    testWidgets('Les écrans s’adaptent à $dimensions', (tester) async {
      tester.view.physicalSize = dimensions;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.text('Se connecter'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const MaterialApp(
          home: DetailVetementPage(
            vetement: {
              'titre': 'Pantalon beige',
              'taille': 'M',
              'marque': 'Test',
              'prix': 200,
              'categorie': 'Pantalon',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pantalon beige'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const BanniereCollection(),
                  SizedBox(
                    width: largeur < 600 ? 150 : 250,
                    height: 350,
                    child: CarteVetement(
                      vetement: const {
                        'titre': 'Pantalon beige',
                        'taille': 'M',
                        'prix': 200,
                        'categorie': 'Pantalon',
                      },
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pantalon beige'), findsOneWidget);
      expect(find.text('PANTALON'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
