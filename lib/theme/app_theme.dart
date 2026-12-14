import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Thème de l'application : il applique automatiquement les couleurs
/// et la police du Figma à tous les widgets (boutons, champs, AppBar...).
class AppTheme {
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.marine,
        primary: AppColors.marine,
      ),
      scaffoldBackgroundColor: AppColors.mentheClair,
    );

    return base.copyWith(
      // Police à empattements (serif), proche de celle du Figma
      textTheme: GoogleFonts.alegreyaTextTheme(base.textTheme),

      // Barre du haut des écrans internes
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.marine,
        foregroundColor: Colors.white,
        centerTitle: true,
        titleTextStyle: GoogleFonts.alegreya(fontSize: 22, color: Colors.white),
      ),

      // Boutons bleu marine, texte blanc, sur toute la largeur
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.marine,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.alegreya(fontSize: 18, letterSpacing: 2),
        ),
      ),

            // Champs de saisie gris clair, coins arrondis.
      // UnderlineInputBorder : le petit titre (label) reste À L'INTÉRIEUR du champ.
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.champ,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: UnderlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide.none,
        ),
        // Quand on écrit dans le champ : un trait bleu marine en bas
        focusedBorder: UnderlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: AppColors.marine, width: 2),
        ),
      ),
      // Bouton flottant "+" des listes
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.marine,
        foregroundColor: Colors.white,
      ),
    );
  }
}