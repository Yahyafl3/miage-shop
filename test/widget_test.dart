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
}
