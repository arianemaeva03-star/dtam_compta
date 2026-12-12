/// Actif = ce que l'entreprise possède. Passif = ce qu'elle doit.
enum TypeBilan { actif, passif }

/// Un bien (ex. : camion, ordinateur, argent en banque)
/// ou une dette (ex. : emprunt bancaire) inscrit au bilan.
class ElementBilan {
  final int id;
  String nom;
  TypeBilan type;
  double montant;

  ElementBilan({
    required this.id,
    required this.nom,
    required this.type,
    required this.montant,
  });
}