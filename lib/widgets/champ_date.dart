import 'package:flutter/material.dart';

import '../outils/format.dart';

/// Champ qui ouvre un calendrier pour choisir une date.
/// Réutilisé dans les formulaires (produit, achat, vente, charge).
class ChampDate extends StatelessWidget {
  final String libelle;
  final DateTime? date;
  final ValueChanged<DateTime?> onChanged; // appelé quand la date change
  final bool optionnel; // true = on peut enlever la date

  const ChampDate({
    super.key,
    required this.libelle,
    required this.date,
    required this.onChanged,
    this.optionnel = false,
  });

  /// Ouvre le calendrier et renvoie la date choisie
  Future<void> _choisirDate(BuildContext context) async {
    final choisie = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (choisie != null) {
      onChanged(choisie);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _choisirDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: libelle,
          // Si la date est facultative et remplie : bouton pour l'enlever
          suffixIcon: (optionnel && date != null)
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Enlever la date',
                  onPressed: () => onChanged(null),
                )
              : const Icon(Icons.calendar_month),
        ),
        child: Text(
          date == null ? 'Aucune date' : formatDate(date!),
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}