import 'package:flutter/material.dart';

import '../services/calculs.dart';
import '../theme/app_colors.dart';
import '../widgets/choix_periode.dart';
import '../widgets/ligne_montant.dart';

/// Écran des taxes : TVH perçue, TVH payée et montant à remettre à l'État.
class EcranTaxes extends StatefulWidget {
  const EcranTaxes({super.key});

  @override
  State<EcranTaxes> createState() => _EcranTaxesState();
}

class _EcranTaxesState extends State<EcranTaxes> {
  DateTime? _mois; // null = toute la période

  @override
  Widget build(BuildContext context) {
    final percue = Calculs.tvhPercue(mois: _mois);
    final payee = Calculs.tvhPayee(mois: _mois);
    final aRemettre = Calculs.tvhARemettre(mois: _mois);
    final remboursement = aRemettre < 0; // l'État doit rembourser l'entreprise

    return Scaffold(
      appBar: AppBar(title: const Text('Taxes (TVH)')),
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

              // ----- Calcul de la TVH -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'TVH de l\'Ontario : 13 %',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      LigneMontant('TVH perçue sur les ventes', percue),
                      LigneMontant('- TVH payée sur les achats et les charges (CTI)', payee),
                      const Divider(),
                      LigneMontant(
                        remboursement
                            ? 'Remboursement à recevoir de l\'État'
                            : 'TVH à remettre à l\'État',
                        aRemettre.abs(),
                        gras: true,
                        couleur: remboursement ? AppColors.succes : AppColors.erreur,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ----- Explication -----
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comment ça marche ?',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text('• Quand l\'entreprise vend, elle encaisse la TVH auprès du client : '
                          'c\'est la TVH perçue.'),
                      SizedBox(height: 4),
                      Text('• Quand elle achète, elle paie de la TVH : ce sont les crédits '
                          'de taxe sur les intrants (CTI), qu\'elle peut récupérer.'),
                      SizedBox(height: 4),
                      Text('• Elle remet à l\'État la différence. Si elle a payé plus '
                          'qu\'elle n\'a perçu, l\'État la rembourse.'),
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