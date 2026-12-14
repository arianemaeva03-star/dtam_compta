import 'package:flutter/material.dart';

import '../outils/format.dart';

/// Une ligne "libellé ............ montant", utilisée dans les tableaux
/// des écrans Taxes, Résultat et Bilan.
class LigneMontant extends StatelessWidget {
  final String libelle;
  final double montant;
  final bool gras;
  final Color? couleur;

  const LigneMontant(
    this.libelle,
    this.montant, {
    super.key,
    this.gras = false,
    this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: gras ? 18 : 16,
      fontWeight: gras ? FontWeight.bold : FontWeight.normal,
      color: couleur,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(libelle, style: style)),
          Text(formatMontant(montant), style: style),
        ],
      ),
    );
  }
}