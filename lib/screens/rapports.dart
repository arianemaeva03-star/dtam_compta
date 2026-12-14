import 'package:flutter/material.dart';

import '../outils/format.dart';
import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';

/// Écran des rapports : compare ce mois-ci au mois dernier
/// et explique pourquoi les chiffres montent ou descendent.
class EcranRapports extends StatelessWidget {
  const EcranRapports({super.key});

  static bool _memeMois(DateTime date, DateTime mois) {
    return date.year == mois.year && date.month == mois.month;
  }

  /// Variation en % entre deux valeurs (null si on ne peut pas la calculer)
  static double? _variation(double avant, double maintenant) {
    if (avant == 0) return null;
    return (maintenant - avant) / avant.abs() * 100;
  }

  /// Une ligne : mois dernier, ce mois-ci et la variation avec une flèche
  Widget _ligneComparaison(
    String titre,
    double avant,
    double maintenant, {
    bool hausseEstBonne = true, // pour les charges, une hausse est mauvaise
  }) {
    final variation = _variation(avant, maintenant);
    Color couleur = Colors.grey;
    IconData icone = Icons.remove;
    if (variation != null && variation != 0) {
      final hausse = variation > 0;
      icone = hausse ? Icons.arrow_upward : Icons.arrow_downward;
      couleur = (hausse == hausseEstBonne) ? AppColors.succes : AppColors.erreur;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Row(
            children: [
              Expanded(child: Text('Mois dernier : ${formatMontant(avant)}')),
              Expanded(child: Text('Ce mois-ci : ${formatMontant(maintenant)}')),
              Icon(icone, color: couleur, size: 20),
              Text(
                variation == null ? '-' : '${variation.toStringAsFixed(1)} %',
                style: TextStyle(color: couleur, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Les explications, écrites selon les chiffres (règles simples avec des if)
  List<String> _analyser(DateTime ceMois, DateTime moisDernier) {
    final messages = <String>[];

    // ----- 1. Chiffre d'affaires -----
    final caAvant = Calculs.chiffreAffaires(mois: moisDernier);
    final caMaintenant = Calculs.chiffreAffaires(mois: ceMois);
    final variationCA = _variation(caAvant, caMaintenant);

    // Nombre de ventes et quantités vendues de chaque mois
    int nbAvant = 0;
    int nbMaintenant = 0;
    int qteAvant = 0;
    int qteMaintenant = 0;
    for (final v in donnees.ventes) {
      if (_memeMois(v.date, moisDernier)) {
        nbAvant++;
        qteAvant += v.quantite;
      }
      if (_memeMois(v.date, ceMois)) {
        nbMaintenant++;
        qteMaintenant += v.quantite;
      }
    }

    if (variationCA == null) {
      messages.add('Pas de ventes le mois dernier : impossible de comparer le chiffre d\'affaires.');
    } else if (variationCA < 0) {
      messages.add('📉 Le chiffre d\'affaires a baissé de ${(-variationCA).toStringAsFixed(1)} %.');
      if (nbMaintenant < nbAvant) {
        messages.add('   Raison : moins de ventes ($nbMaintenant ce mois-ci contre $nbAvant le mois dernier).');
      }
      if (qteMaintenant < qteAvant) {
        messages.add('   Les quantités vendues ont diminué ($qteMaintenant unités contre $qteAvant).');
      }
    } else if (variationCA > 0) {
      messages.add('📈 Le chiffre d\'affaires a augmenté de ${variationCA.toStringAsFixed(1)} %.');
      if (nbMaintenant > nbAvant) {
        messages.add('   Raison : plus de ventes ($nbMaintenant ce mois-ci contre $nbAvant le mois dernier).');
      }
      if (qteMaintenant > qteAvant) {
        messages.add('   Les quantités vendues ont augmenté ($qteMaintenant unités contre $qteAvant).');
      }
    } else {
      messages.add('Le chiffre d\'affaires est stable.');
    }

    // ----- 2. Taux de marge -----
    if (caAvant > 0 && caMaintenant > 0) {
      final tauxAvant = Calculs.margeBrute(mois: moisDernier) / caAvant * 100;
      final tauxMaintenant = Calculs.margeBrute(mois: ceMois) / caMaintenant * 100;
      final texte = '${tauxAvant.toStringAsFixed(1)} % → ${tauxMaintenant.toStringAsFixed(1)} %';
      if (tauxMaintenant < tauxAvant - 1) {
        messages.add('⚠ Le taux de marge a baissé ($texte) : les produits sont vendus moins cher '
            'ou ce sont des produits moins rentables.');
      } else if (tauxMaintenant > tauxAvant + 1) {
        messages.add('✅ Le taux de marge s\'améliore ($texte) : vous vendez des produits plus rentables.');
      } else {
        messages.add('Le taux de marge est stable ($texte).');
      }
    }

    // ----- 3. Charges -----
    final chAvant = Calculs.totalCharges(mois: moisDernier);
    final chMaintenant = Calculs.totalCharges(mois: ceMois);
    final variationCh = _variation(chAvant, chMaintenant);
    if (variationCh != null && variationCh > 0) {
      messages.add('⚠ Les charges ont augmenté de ${variationCh.toStringAsFixed(1)} %.');
      // On cherche la catégorie qui a le plus augmenté
      final avant = Calculs.chargesParCategorie(mois: moisDernier);
      final maintenant = Calculs.chargesParCategorie(mois: ceMois);
      String categorieEnHausse = '';
      double plusGrandeHausse = 0;
      for (final entree in maintenant.entries) {
        final hausse = entree.value - (avant[entree.key] ?? 0);
        if (hausse > plusGrandeHausse) {
          plusGrandeHausse = hausse;
          categorieEnHausse = entree.key;
        }
      }
      if (categorieEnHausse.isNotEmpty) {
        messages.add('   Principale hausse : $categorieEnHausse (+${formatMontant(plusGrandeHausse)}).');
      }
    } else if (variationCh != null && variationCh < 0) {
      messages.add('✅ Les charges ont baissé de ${(-variationCh).toStringAsFixed(1)} %.');
    }

    // ----- 4. Produits expirés encore en stock -----
    int nbExpires = 0;
    double perte = 0;
    for (final p in donnees.produits) {
      final stock = donnees.stockFinal(p);
      if (p.estExpire && stock > 0) {
        nbExpires++;
        perte += stock * p.prixAchat;
      }
    }
    if (nbExpires > 0) {
      messages.add('🗑 $nbExpires produit(s) expiré(s) en stock : perte possible de ${formatMontant(perte)}.');
    }

    // ----- 5. Produit le plus rentable ce mois-ci -----
    final margeParProduit = <int, double>{};
    for (final v in donnees.ventes) {
      if (!_memeMois(v.date, ceMois)) continue;
      final p = donnees.trouverProduit(v.produitId);
      if (p == null) continue;
      margeParProduit[p.id] = (margeParProduit[p.id] ?? 0) + v.quantite * (v.prixUnitaire - p.prixAchat);
    }
    int? meilleurId;
    double meilleureMarge = 0;
    for (final entree in margeParProduit.entries) {
      if (meilleurId == null || entree.value > meilleureMarge) {
        meilleurId = entree.key;
        meilleureMarge = entree.value;
      }
    }
    if (meilleurId != null) {
      final nom = donnees.trouverProduit(meilleurId)?.nom ?? '';
      messages.add('🏆 Produit le plus rentable ce mois-ci : $nom (marge de ${formatMontant(meilleureMarge)}).');
    }

    return messages;
  }

  @override
  Widget build(BuildContext context) {
    final maintenant = DateTime.now();
    final ceMois = DateTime(maintenant.year, maintenant.month);
    final moisDernier = DateTime(maintenant.year, maintenant.month - 1);
    final messages = _analyser(ceMois, moisDernier);

    return Scaffold(
      appBar: AppBar(title: const Text('Rapports')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ----- Comparaison des deux mois -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ce mois-ci comparé au mois dernier',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      _ligneComparaison(
                        'Chiffre d\'affaires',
                        Calculs.chiffreAffaires(mois: moisDernier),
                        Calculs.chiffreAffaires(mois: ceMois),
                      ),
                      _ligneComparaison(
                        'Marge brute',
                        Calculs.margeBrute(mois: moisDernier),
                        Calculs.margeBrute(mois: ceMois),
                      ),
                      _ligneComparaison(
                        'Charges',
                        Calculs.totalCharges(mois: moisDernier),
                        Calculs.totalCharges(mois: ceMois),
                        hausseEstBonne: false,
                      ),
                      _ligneComparaison(
                        'Résultat net',
                        Calculs.resultatNet(mois: moisDernier),
                        Calculs.resultatNet(mois: ceMois),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ----- Analyse en phrases -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Analyse',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      ...messages.map((m) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(m, style: const TextStyle(fontSize: 16)),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}