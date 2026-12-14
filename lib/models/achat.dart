import '../outils/taxes.dart';

/// Un achat fait auprès d'un fournisseur. Il ajoute des unités au stock.
class Achat {
  final int id;
  int produitId; // le produit acheté (voir Produit.id)
  String fournisseur;
  int quantite;
  double prixUnitaire; // avant taxes
  DateTime date;

  Achat({
    required this.id,
    required this.produitId,
    required this.fournisseur,
    required this.quantite,
    required this.prixUnitaire,
    required this.date,
  });

  double get montantHT => quantite * prixUnitaire; // HT = hors taxes
  double get tvh => Taxes.calculerTvh(montantHT); // TVH payée : l'entreprise la récupère
  double get montantTTC => montantHT + tvh; // TTC = toutes taxes comprises

  /// Transforme l'objet en Map, pour le sauvegarder en JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'produitId': produitId,
        'fournisseur': fournisseur,
        'quantite': quantite,
        'prixUnitaire': prixUnitaire,
        'date': date.toIso8601String(),
      };

  /// Recrée l'objet à partir du JSON sauvegardé
  factory Achat.fromJson(Map<String, dynamic> json) => Achat(
        id: json['id'],
        produitId: json['produitId'],
        fournisseur: json['fournisseur'],
        quantite: json['quantite'],
        prixUnitaire: (json['prixUnitaire'] as num).toDouble(),
        date: DateTime.parse(json['date']),
      );
}
