// Fonctions de validation réutilisées dans tous les formulaires.
// Chaque validateur retourne null si la valeur est bonne,
// ou un message d'erreur sinon (comme vu dans le cours sur les formulaires).

/// Transforme un texte en nombre. Accepte la virgule : "12,50" donne 12.5
double? lireNombre(String? texte) {
  if (texte == null) return null;
  return double.tryParse(texte.trim().replaceAll(',', '.'));
}

String? validerObligatoire(String? valeur) {
  if (valeur == null || valeur.trim().isEmpty) {
    return 'Ce champ est obligatoire';
  }
  return null;
}

String? validerMontant(String? valeur) {
  final nombre = lireNombre(valeur);
  if (nombre == null) {
    return 'Entrez un montant valide (ex. : 12,50)';
  }
  if (nombre < 0) {
    return 'Le montant ne peut pas être négatif';
  }
  return null;
}

/// Vérifie un nombre entier (quantité). "minimum" est la plus petite valeur acceptée.
String? validerEntier(String? valeur, {int minimum = 0}) {
  final nombre = int.tryParse(valeur?.trim() ?? '');
  if (nombre == null) {
    return 'Entrez un nombre entier (ex. : 10)';
  }
  if (nombre < minimum) {
    return 'La valeur doit être au moins $minimum';
  }
  return null;
}

/// Vérifie qu'une adresse e-mail a la bonne forme : nom@domaine.extension
String? validerEmail(String? valeur) {
  if (valeur == null || valeur.trim().isEmpty) {
    return 'Ce champ est obligatoire';
  }
  final forme = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!forme.hasMatch(valeur.trim())) {
    return 'Adresse e-mail invalide (ex. : nom@exemple.ca)';
  }
  return null;
}

/// Seules les adresses de l'entreprise (qui se terminent par @dtam.ca) sont acceptées
String? validerEmailDtam(String? valeur) {
  final erreur = validerEmail(valeur); // d'abord, la forme de l'adresse
  if (erreur != null) return erreur;
  if (!valeur!.trim().toLowerCase().endsWith('@dtam.ca')) {
        return 'Utilisez votre adresse de l\'entreprise (ex. : nom@dtam.ca)';
  }
  return null;
}