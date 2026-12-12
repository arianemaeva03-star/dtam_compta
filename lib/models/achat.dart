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
}