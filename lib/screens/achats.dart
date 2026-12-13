import 'package:flutter/material.dart';

import '../models/achat.dart';
import '../outils/format.dart';
import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import 'formulaire_achat.dart';

/// Écran des achats : la liste des achats faits auprès des fournisseurs.
class EcranAchats extends StatefulWidget {
  const EcranAchats({super.key});

  @override
  State<EcranAchats> createState() => _EcranAchatsState();
}

class _EcranAchatsState extends State<EcranAchats> {
  /// Ouvre le formulaire (ajout si achat est null, sinon modification)
  Future<void> _ouvrirFormulaire([Achat? achat]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireAchat(achat: achat)),
    );
    setState(() {}); // au retour, on rafraîchit la liste
  }

  /// Demande une confirmation avant de supprimer
  void _supprimer(Achat achat) {
    final produit = donnees.trouverProduit(achat.produitId);

    // On ne peut pas supprimer un achat si la marchandise a déjà été vendue
    if (produit != null && donnees.stockFinal(produit) - achat.quantite < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible : une partie de cette marchandise a déjà été vendue'),
          backgroundColor: AppColors.erreur,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Supprimer l\'achat'),
          content: Text(
            'Voulez-vous supprimer l\'achat de ${achat.quantite} « ${produit?.nom ?? ''} » '
            'chez ${achat.fournisseur} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(contextDialogue);
                donnees.supprimerAchat(achat.id);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Achat supprimé')),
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
    // Les achats les plus récents en premier
    final achats = [...donnees.achats];
    achats.sort((a, b) => b.date.compareTo(a.date));

    double tvhTotale = 0;
    for (final a in achats) {
      tvhTotale += a.tvh;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Achats')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        tooltip: 'Nouvel achat',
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
                        'Total des achats : ${formatMontant(Calculs.totalAchats())}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text('TVH payée (récupérable) : ${formatMontant(tvhTotale)}'),
                      Text('${achats.length} achats'),
                    ],
                  ),
                ),
              ),

              // ----- Liste des achats -----
              Expanded(
                child: achats.isEmpty
                    ? const Center(child: Text('Aucun achat. Appuyez sur + pour en ajouter.'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: achats.length,
                        itemBuilder: (context, index) {
                          final a = achats[index];
                          final produit = donnees.trouverProduit(a.produitId);
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.marine,
                                child: Icon(Icons.shopping_cart, color: Colors.white),
                              ),
                              title: Text(
                                '${produit?.nom ?? 'Produit supprimé'} : '
                                '${a.quantite} x ${formatMontant(a.prixUnitaire)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${a.fournisseur} • ${formatDate(a.date)}\n'
                                'Avant taxes : ${formatMontant(a.montantHT)} • '
                                'TVH : ${formatMontant(a.tvh)} • '
                                'Total : ${formatMontant(a.montantTTC)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    tooltip: 'Modifier',
                                    onPressed: () => _ouvrirFormulaire(a),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.erreur),
                                    tooltip: 'Supprimer',
                                    onPressed: () => _supprimer(a),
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