import 'package:flutter/material.dart';

import '../models/charge.dart';
import '../outils/format.dart';
import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import 'formulaire_charge.dart';

/// Écran des charges (module FINANCES) : loyer, salaires, électricité...
class EcranCharges extends StatefulWidget {
  const EcranCharges({super.key});

  @override
  State<EcranCharges> createState() => _EcranChargesState();
}

class _EcranChargesState extends State<EcranCharges> {
  /// Ouvre le formulaire (ajout si charge est null, sinon modification)
  Future<void> _ouvrirFormulaire([Charge? charge]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireCharge(charge: charge)),
    );
    setState(() {}); // au retour, on rafraîchit la liste
  }

  /// Demande une confirmation avant de supprimer
  void _supprimer(Charge charge) {
    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Supprimer la charge'),
          content: Text('Voulez-vous supprimer « ${charge.libelle} » ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(contextDialogue);
                donnees.supprimerCharge(charge.id);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Charge supprimée')),
                );
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  /// Une icône différente pour chaque catégorie
  IconData _icone(String categorie) {
    switch (categorie) {
      case 'Loyer':
        return Icons.home_work;
      case 'Salaires':
        return Icons.people;
      case 'Électricité':
        return Icons.bolt;
      case 'Transport':
        return Icons.local_shipping;
      case 'Internet et téléphone':
        return Icons.wifi;
      default:
        return Icons.receipt;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Les charges les plus récentes en premier
    final charges = [...donnees.charges];
    charges.sort((a, b) => b.date.compareTo(a.date));

    double tvhTotale = 0;
    for (final c in charges) {
      tvhTotale += c.tvh;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Finances : charges')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        tooltip: 'Nouvelle charge',
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // ----- Résumé -----
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total des charges : ${formatMontant(Calculs.totalCharges())}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text('TVH payée (récupérable) : ${formatMontant(tvhTotale)}'),
                      Text('${charges.length} charges'),
                    ],
                  ),
                ),
              ),

              // ----- Liste des charges -----
              Expanded(
                child: charges.isEmpty
                    ? const Center(child: Text('Aucune charge. Appuyez sur + pour en ajouter.'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: charges.length,
                        itemBuilder: (context, index) {
                          final c = charges[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.alerte,
                                child: Icon(_icone(c.categorie), color: Colors.white),
                              ),
                              title: Text(
                                '${c.libelle} : ${formatMontant(c.montant)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${c.categorie} • ${formatDate(c.date)}\n'
                                '${c.taxable ? 'TVH : ${formatMontant(c.tvh)}' : 'Sans TVH'}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    tooltip: 'Modifier',
                                    onPressed: () => _ouvrirFormulaire(c),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.erreur),
                                    tooltip: 'Supprimer',
                                    onPressed: () => _supprimer(c),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}