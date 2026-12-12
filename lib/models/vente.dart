import '../outils/taxes.dart';

/// Une vente faite à un client. Elle retire des unités du stock.
class Vente {
  final int id;
  int produitId; // le produit vendu (voir Produit.id)
  String client;
  int quantite;
  double prixUnitaire; // avant taxes
  DateTime date;

  Vente({
    required this.id,
    required this.produitId,
    required this.client,
    required this.quantite,
    required this.prixUnitaire,
    required this.date,
  });

  double get montantHT => quantite * prixUnitaire;
  double get tvh => Taxes.calculerTvh(montantHT); // TVH perçue : à remettre à l'État
  double get montantTTC => montantHT + tvh;
}