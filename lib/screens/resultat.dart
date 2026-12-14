import 'package:flutter/material.dart';

import '../outils/format.dart';
import '../services/calculs.dart';
import '../theme/app_colors.dart';
import '../widgets/choix_periode.dart';
import '../widgets/ligne_montant.dart';

/// Écran du compte de résultat : ventes - coût des ventes - charges = bénéfice ou perte.
class EcranResultat extends StatefulWidget {
  const EcranResultat({super.key});

  @override
  State<EcranResultat> createState() => _EcranResultatState();
}

class _EcranResultatState extends State<EcranResultat> {
  DateTime? _mois; // null = toute la période

  @override
  Widget build(BuildContext context) {
    final ca = Calculs.chiffreAffaires(mois: _mois);
    final cout = Calculs.coutDesVentes(mois: _mois);
    final marge = Calculs.margeBrute(mois: _mois);
    final charges = Calculs.totalCharges(mois: _mois);
    final resultat = Calculs.resultatNet(mois: _mois);
    final double tauxMarge = ca == 0 ? 0 : marge / ca * 100;
    final parCategorie = Calculs.chargesParCategorie(mois: _mois);
    final benefice = resultat >= 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Compte de résultat')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ChoixPeriode(
                mois: _mois,
                onChanged: (nouveauMois) {
                  setState(() {
                    _mois = nouveauMois;
                  });
                },
              ),
              const SizedBox(height: 12),

              // ----- Le compte de résultat -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LigneMontant('Chiffre d\'affaires (ventes)', ca),
                      LigneMontant('- Coût des marchandises vendues', cout),
                      const Divider(),
                      LigneMontant('= Marge brute', marge, gras: true),
                      Text('Taux de marge : ${tauxMarge.toStringAsFixed(1)} %'),
                      const SizedBox(height: 8),
                      LigneMontant('- Charges', charges),
                      const Divider(),
                      LigneMontant(
                        benefice ? '= Bénéfice net' : '= Perte nette',
                        resultat,
                        gras: true,
                        couleur: benefice ? AppColors.succes : AppColors.erreur,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ----- Le message en clair -----
              Card(
                color: benefice ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                child: ListTile(
                  leading: Icon(
                    benefice ? Icons.trending_up : Icons.trending_down,
                    color: benefice ? AppColors.succes : AppColors.erreur,
                    size: 40,
                  ),
                  title: Text(
                    benefice
                        ? 'Après avoir retiré vos charges, vous avez gagné ${formatMontant(resultat)}.'
                        : 'Vos charges dépassent votre marge : perte de ${formatMontant(-resultat)}.',
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ----- Détail des charges par catégorie -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Détail des charges',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      if (parCategorie.isEmpty) const Text('Aucune charge sur cette période.'),
                      ...parCategorie.entries.map((e) => LigneMontant(e.key, e.value)),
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