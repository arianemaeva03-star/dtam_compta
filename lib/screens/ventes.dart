import 'package:flutter/material.dart';

import '../models/vente.dart';
import '../outils/format.dart';
import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import 'formulaire_vente.dart';

/// Écran des ventes : la liste des ventes faites aux clients.
class EcranVentes extends StatefulWidget {
  const EcranVentes({super.key});

  @override
  State<EcranVentes> createState() => _EcranVentesState();
}

class _EcranVentesState extends State<EcranVentes> {
  /// Ouvre le formulaire (ajout si vente est null, sinon modification)
  Future<void> _ouvrirFormulaire([Vente? vente]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireVente(vente: vente)),
    );
    setState(() {}); // au retour, on rafraîchit la liste
  }

  /// Demande une confirmation avant de supprimer.
  /// Supprimer une vente remet la marchandise dans le stock.
  void _supprimer(Vente vente) {
    final produit = donnees.trouverProduit(vente.produitId);
    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Supprimer la vente'),
          content: Text(
            'Voulez-vous supprimer la vente de ${vente.quantite} « ${produit?.nom ?? ''} » '
            'à ${vente.client} ?\nLa marchandise sera remise dans le stock.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(contextDialogue);
                donnees.supprimerVente(vente.id);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vente supprimée')),
                );
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Les ventes les plus récentes en premier
    final ventes = [...donnees.ventes];
    ventes.sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(title: const Text('Ventes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        tooltip: 'Nouvelle vente',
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
                        'Chiffre d\'affaires : ${formatMontant(Calculs.chiffreAffaires())}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text('TVH perçue (à remettre) : ${formatMontant(Calculs.tvhPercue())}'),
                      Text('Marge brute : ${formatMontant(Calculs.margeBrute())}'),
                      Text('${ventes.length} ventes'),
                    ],
                  ),
                ),
              ),

              // ----- Liste des ventes -----
              Expanded(
                child: ventes.isEmpty
                    ? const Center(child: Text('Aucune vente. Appuyez sur + pour en ajouter.'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: ventes.length,
                        itemBuilder: (context, index) {
                          final v = ventes[index];
                          final produit = donnees.trouverProduit(v.produitId);
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.succes,
                                child: Icon(Icons.sell, color: Colors.white),
                              ),
                              title: Text(
                                '${produit?.nom ?? 'Produit supprimé'} : '
                                '${v.quantite} x ${formatMontant(v.prixUnitaire)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${v.client} • ${formatDate(v.date)}\n'
                                'Avant taxes : ${formatMontant(v.montantHT)} • '
                                'TVH : ${formatMontant(v.tvh)} • '
                                'Total : ${formatMontant(v.montantTTC)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    tooltip: 'Modifier',
                                    onPressed: () => _ouvrirFormulaire(v),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.erreur),
                                    tooltip: 'Supprimer',
                                    onPressed: () => _supprimer(v),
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