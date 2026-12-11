import 'package:flutter/material.dart';

/// Couleurs reprises du prototype Figma de DTAM Compta.
/// Je les regroupe ici pour pouvoir les changer à un seul endroit.
class AppColors {
  static const Color menthe = Color(0xFF86D9C1); // fond des écrans connexion / inscription
  static const Color mentheClair = Color(0xFFA5E0CF); // fond de l'accueil et des autres écrans
  static const Color marine = Color(0xFF1D3557); // boutons et titres
  static const Color champ = Color(0xFFF2F2F2); // fond des champs de saisie
  static const Color bleuIcone = Color(0xFF2F6FED); // icônes (compte, menus, flèches)

  // Couleurs pour les messages et les alertes
  static const Color succes = Color(0xFF2E7D32); // bénéfice
  static const Color erreur = Color(0xFFC62828); // perte, produit expiré
  static const Color alerte = Color(0xFFEF6C00); // produit qui expire bientôt
}