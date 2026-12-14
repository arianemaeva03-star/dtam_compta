import '../models/element_bilan.dart';
import 'donnees.dart';

/// Tous les calculs comptables de l'application.
/// Le paramètre "mois" est optionnel : s'il est donné, on ne compte
/// que les opérations de ce mois-là ; sinon, on compte tout.
class Calculs {
  static bool _dansLeMois(DateTime date, DateTime? mois) {
    if (mois == null) return true;
    return date.year == mois.year && date.month == mois.month;
  }

  // ===================== COMPTE DE RÉSULTAT =====================

  /// Chiffre d'affaires = total des ventes (avant taxes)
  static double chiffreAffaires({DateTime? mois}) {
    double total = 0;
    for (final v in donnees.ventes) {
      if (_dansLeMois(v.date, mois)) total += v.montantHT;
    }
    return total;
  }

  /// Ce qu'ont coûté les produits vendus (quantité vendue x prix d'achat).
  /// Les produits achetés mais pas encore vendus restent dans le stock.
  static double coutDesVentes({DateTime? mois}) {
    double total = 0;
    for (final v in donnees.ventes) {
      if (!_dansLeMois(v.date, mois)) continue;
      final produit = donnees.trouverProduit(v.produitId);
      if (produit != null) total += v.quantite * produit.prixAchat;
    }
    return total;
  }

  /// Marge brute = chiffre d'affaires - coût des produits vendus
  static double margeBrute({DateTime? mois}) {
    return chiffreAffaires(mois: mois) - coutDesVentes(mois: mois);
  }

  static double totalAchats({DateTime? mois}) {
    double total = 0;
    for (final a in donnees.achats) {
      if (_dansLeMois(a.date, mois)) total += a.montantHT;
    }
    return total;
  }

  static double totalCharges({DateTime? mois}) {
    double total = 0;
    for (final c in donnees.charges) {
      if (_dansLeMois(c.date, mois)) total += c.montant;
    }
    return total;
  }
  /// Total des charges pour chaque catégorie (ex. : Loyer : 600 $)
  static Map<String, double> chargesParCategorie({DateTime? mois}) {
    final totaux = <String, double>{};
    for (final c in donnees.charges) {
      if (_dansLeMois(c.date, mois)) {
        totaux[c.categorie] = (totaux[c.categorie] ?? 0) + c.montant;
      }
    }
    return totaux;
  }
  /// Résultat net = marge brute - charges (positif = bénéfice, négatif = perte)
  static double resultatNet({DateTime? mois}) {
    return margeBrute(mois: mois) - totalCharges(mois: mois);
  }

  // ===================== TAXES (TVH) =====================

  /// TVH perçue sur les ventes (encaissée auprès des clients)
  static double tvhPercue({DateTime? mois}) {
    double total = 0;
    for (final v in donnees.ventes) {
      if (_dansLeMois(v.date, mois)) total += v.tvh;
    }
    return total;
  }

  /// TVH payée sur les achats et les charges : ce sont les
  /// crédits de taxe sur les intrants (CTI), que l'entreprise récupère.
  static double tvhPayee({DateTime? mois}) {
    double total = 0;
    for (final a in donnees.achats) {
      if (_dansLeMois(a.date, mois)) total += a.tvh;
    }
    for (final c in donnees.charges) {
      if (_dansLeMois(c.date, mois)) total += c.tvh;
    }
    return total;
  }

  /// À remettre à l'État = TVH perçue - TVH payée.
  /// Si le résultat est négatif, l'État rembourse l'entreprise.
  static double tvhARemettre({DateTime? mois}) {
    return tvhPercue(mois: mois) - tvhPayee(mois: mois);
  }

  // ===================== BILAN =====================

  /// Valeur du stock = quantité en stock x prix d'achat, pour chaque produit
  static double valeurStock() {
    double total = 0;
    for (final p in donnees.produits) {
      total += donnees.stockFinal(p) * p.prixAchat;
    }
    return total;
  }

  /// Actif = biens de l'entreprise + valeur du stock
  static double totalActif() {
    double total = valeurStock();
    for (final e in donnees.elementsBilan) {
      if (e.type == TypeBilan.actif) total += e.montant;
    }
    return total;
  }

  /// Passif = dettes de l'entreprise
  static double totalPasif() {
    double total = 0;
    for (final e in donnees.elementsBilan) {
      if (e.type == TypeBilan.passif) total += e.montant;
    }
    return total;
  }

  /// Ce que vaut vraiment l'entreprise = actif - passif
  static double capitauxPropres() {
    return totalActif() - totalPasif();
  }
}