/// Taxe de vente en Ontario : la TVH (taxe de vente harmonisée) de 13 %.
/// Elle regroupe la taxe fédérale (5 %) et la taxe de l'Ontario (8 %).
class Taxes {
  static const double tauxTvh = 0.13;

  /// Calcule la TVH sur un montant avant taxes.
  static double calculerTvh(double montantHT) {
    return montantHT * tauxTvh;
  }
}