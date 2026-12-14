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

  /// Transforme l'objet en Map, pour le sauvegarder en JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'type': type.name, // "actif" ou "passif"
        'montant': montant,
      };

  /// Recrée l'objet à partir du JSON sauvegardé
  factory ElementBilan.fromJson(Map<String, dynamic> json) => ElementBilan(
        id: json['id'],
        nom: json['nom'],
        type: TypeBilan.values.byName(json['type']),
        montant: (json['montant'] as num).toDouble(),
      );
}