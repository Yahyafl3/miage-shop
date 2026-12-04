import 'package:flutter/material.dart';

const couleurFond = Color(0xFFF8F6F1);
const couleurSurface = Color(0xFFEDE8DE);
const couleurVert = Color(0xFF35483A);
const couleurMarron = Color(0xFF705543);
const couleurTexte = Color(0xFF282B24);
const couleurSecondaire = Color(0xFF77796F);

ThemeData creerTheme() {
  final couleurs = ColorScheme.fromSeed(
    seedColor: couleurVert,
    primary: couleurVert,
    secondary: couleurMarron,
    surface: couleurFond,
    error: const Color(0xFF9B443A),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: couleurs,
    scaffoldBackgroundColor: couleurFond,
    fontFamily: 'sans-serif',
    appBarTheme: const AppBarTheme(
      backgroundColor: couleurFond,
      foregroundColor: couleurTexte,
      elevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      iconTheme: WidgetStateProperty.resolveWith(
        (etats) => IconThemeData(
          color: etats.contains(WidgetState.selected)
              ? couleurVert
              : couleurSecondaire,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (etats) => TextStyle(
          color: etats.contains(WidgetState.selected)
              ? couleurVert
              : couleurSecondaire,
          fontWeight: etats.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w400,
          fontSize: 12,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: .55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD8D3C9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD8D3C9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: couleurVert, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: couleurVert,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFD8D9D0),
        disabledForegroundColor: couleurSecondaire,
        elevation: 0,
        minimumSize: const Size(0, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    ),
  );
}

class ContenuCentre extends StatelessWidget {
  const ContenuCentre({super.key, required this.child, this.largeur = 1100});
  final Widget child;
  final double largeur;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: largeur),
      child: child,
    ),
  );
}

class TitreSection extends StatelessWidget {
  const TitreSection({
    super.key,
    required this.surtitre,
    required this.titre,
    this.description,
  });
  final String surtitre;
  final String titre;
  final String? description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        surtitre.toUpperCase(),
        style: const TextStyle(
          color: couleurMarron,
          fontWeight: FontWeight.w700,
          fontSize: 10,
          letterSpacing: 2,
        ),
      ),
      const SizedBox(height: 9),
      Text(
        titre,
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(fontFamily: 'serif', color: couleurTexte),
      ),
      if (description != null) ...[
        const SizedBox(height: 8),
        Text(
          description!,
          style: const TextStyle(color: couleurSecondaire, height: 1.5),
        ),
      ],
    ],
  );
}

class LigneInformation extends StatelessWidget {
  const LigneInformation({
    super.key,
    required this.libelle,
    required this.valeur,
  });
  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            libelle,
            style: const TextStyle(color: couleurSecondaire, fontSize: 13),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            valeur.isEmpty ? '—' : valeur,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: couleurTexte,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
