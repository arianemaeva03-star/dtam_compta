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

  /// Transforme l'objet en Map, pour le sauvegarder en JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'produitId': produitId,
        'client': client,
        'quantite': quantite,
        'prixUnitaire': prixUnitaire,
        'date': date.toIso8601String(),
      };

  /// Recrée l'objet à partir du JSON sauvegardé
  factory Vente.fromJson(Map<String, dynamic> json) => Vente(
        id: json['id'],
        produitId: json['produitId'],
        client: json['client'],
        quantite: json['quantite'],
        prixUnitaire: (json['prixUnitaire'] as num).toDouble(),
        date: DateTime.parse(json['date']),
      );
}