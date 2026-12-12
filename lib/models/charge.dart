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
}