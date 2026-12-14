import 'package:flutter/material.dart';

/// Boutons pour choisir la période des calculs :
/// tout, ce mois-ci ou le mois dernier. "mois" vaut null pour "Tout".
class ChoixPeriode extends StatelessWidget {
  final DateTime? mois;
  final ValueChanged<DateTime?> onChanged;

  const ChoixPeriode({super.key, required this.mois, required this.onChanged});

  bool _memeMois(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.year == b.year && a.month == b.month;
  }

  @override
  Widget build(BuildContext context) {
    final maintenant = DateTime.now();
    final ceMois = DateTime(maintenant.year, maintenant.month);
    final moisDernier = DateTime(maintenant.year, maintenant.month - 1);

    // Chaque choix : un texte et le mois correspondant
    final choix = <String, DateTime?>{
      'Tout': null,
      'Ce mois-ci': ceMois,
      'Mois dernier': moisDernier,
    };

    return Wrap(
      spacing: 8,
      children: choix.entries.map((c) {
        return ChoiceChip(
          label: Text(c.key),
          selected: _memeMois(mois, c.value),
          onSelected: (_) => onChanged(c.value),
        );
      }).toList(),
    );
  }
}

