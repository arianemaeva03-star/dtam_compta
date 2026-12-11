/// Fonctions pour afficher les montants et les dates en français.

/// Exemple : 1250.5 devient "1 250,50 $"
String formatMontant(double montant) {
  final negatif = montant < 0;
  final parties = montant.abs().toStringAsFixed(2).split('.');
  final entier = parties[0];

  // On ajoute un espace tous les 3 chiffres (milliers)
  final buffer = StringBuffer();
  for (int i = 0; i < entier.length; i++) {
    if (i > 0 && (entier.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(entier[i]);
  }

  return '${negatif ? '-' : ''}$buffer,${parties[1]} \$';
}

/// Exemple : DateTime(2026, 12, 3) devient "03/12/2026"
String formatDate(DateTime date) {
  final jour = date.day.toString().padLeft(2, '0');
  final mois = date.month.toString().padLeft(2, '0');
  return '$jour/$mois/${date.year}';
}