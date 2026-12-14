import 'package:flutter/material.dart';

import '../services/donnees.dart';
import '../theme/app_colors.dart';

/// Rond bleu avec les initiales de l'utilisateur connecté (ex. : "UD").
class AvatarUtilisateur extends StatelessWidget {
  final double rayon;

  const AvatarUtilisateur({super.key, this.rayon = 18});

  /// "Utilisateur Démo" donne "UD"
  String _initiales() {
    final nom = donnees.utilisateurConnecte?.nomComplet.trim() ?? '';
    if (nom.isEmpty) return '?';
    final mots = nom.split(' ').where((m) => m.isNotEmpty).toList();
    String resultat = mots[0][0];
    if (mots.length > 1) resultat += mots[1][0];
    return resultat.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: rayon,
      backgroundColor: AppColors.bleuIcone,
      child: Text(
        _initiales(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: rayon * 0.8,
        ),
      ),
    );
  }
}