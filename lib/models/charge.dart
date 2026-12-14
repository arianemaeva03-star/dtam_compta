import '../outils/taxes.dart';

/// Les catégories de charges proposées dans le formulaire.
const List<String> categoriesCharges = [
  'Loyer',
  'Salaires',
  'Électricité',
  'Transport',
  'Internet et téléphone',
  'Autre',
];

/// Une dépense de l'entreprise autre qu'un achat de marchandises.
class Charge {
  final int id;
  String libelle; // description (ex. : "Loyer de décembre")
  String categorie;
  double montant; // avant taxes
  bool taxable; // les salaires, par exemple, n'ont pas de TVH
  DateTime date;

  Charge({
    required this.id,
    required this.libelle,
    required this.categorie,
    required this.montant,
    required this.taxable,
    required this.date,
  });

  double get tvh => taxable ? Taxes.calculerTvh(montant) : 0;

  /// Transforme l'objet en Map, pour le sauvegarder en JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'libelle': libelle,
        'categorie': categorie,
        'montant': montant,
        'taxable': taxable,
        'date': date.toIso8601String(),
      };

  /// Recrée l'objet à partir du JSON sauvegardé
  factory Charge.fromJson(Map<String, dynamic> json) => Charge(
        id: json['id'],
        libelle: json['libelle'],
        categorie: json['categorie'],
        montant: (json['montant'] as num).toDouble(),
        taxable: json['taxable'],
        date: DateTime.parse(json['date']),
      );
}