import 'package:flutter/material.dart';

import '../models/element_bilan.dart';
import '../outils/format.dart';
import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../widgets/ligne_montant.dart';
import 'formulaire_bilan.dart';

/// Écran du bilan : ce que l'entreprise possède (actif),
/// ce qu'elle doit (passif) et ce qu'elle vaut (capitaux propres).
class EcranBilan extends StatefulWidget {
  const EcranBilan({super.key});

  @override
  State<EcranBilan> createState() => _EcranBilanState();
}

class _EcranBilanState extends State<EcranBilan> {
  /// Ouvre le formulaire (ajout si element est null, sinon modification)
  Future<void> _ouvrirFormulaire([ElementBilan? element]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireBilan(element: element)),
    );
    setState(() {}); // au retour, on rafraîchit le bilan
  }

  /// Demande une confirmation avant de supprimer
  void _supprimer(ElementBilan element) {
    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Supprimer l\'élément'),
          content: Text('Voulez-vous retirer « ${element.nom} » du bilan ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(contextDialogue);
                donnees.supprimerElementBilan(element.id);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Élément supprimé')),
                );
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  /// Une ligne du bilan avec les boutons modifier et supprimer
  Widget _ligneElement(ElementBilan e) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(e.nom),
      subtitle: Text(formatMontant(e.montant)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Modifier',
            onPressed: () => _ouvrirFormulaire(e),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.erreur),
            tooltip: 'Supprimer',
            onPressed: () => _supprimer(e),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actifs = donnees.elementsBilan.where((e) => e.type == TypeBilan.actif).toList();
    final passifs = donnees.elementsBilan.where((e) => e.type == TypeBilan.passif).toList();
    final capitaux = Calculs.capitauxPropres();

    return Scaffold(
      appBar: AppBar(title: const Text('Bilan')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        tooltip: 'Ajouter un bien ou une dette',
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            children: [
              // ----- ACTIF : ce que l'entreprise possède -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ACTIF : ce que l\'entreprise possède',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      // La valeur du stock est calculée automatiquement
                      LigneMontant('Stock de marchandises (calculé)', Calculs.valeurStock()),
                      ...actifs.map(_ligneElement),
                      const Divider(),
                      LigneMontant('Total de l\'actif', Calculs.totalActif(), gras: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ----- PASSIF : ce que l'entreprise doit -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PASSIF : ce que l\'entreprise doit',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      if (passifs.isEmpty) const Text('Aucune dette.'),
                      ...passifs.map(_ligneElement),
                      const Divider(),
                      LigneMontant('Total du passif', Calculs.totalPasif(), gras: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ----- Ce que vaut l'entreprise -----
              Card(
                color: capitaux >= 0 ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LigneMontant(
                        'Capitaux propres (actif - passif)',
                        capitaux,
                        gras: true,
                        couleur: capitaux >= 0 ? AppColors.succes : AppColors.erreur,
                      ),
                      const Text(
                        'C\'est ce que vaut vraiment l\'entreprise : '
                        'ce qu\'elle possède moins ce qu\'elle doit.',
                      ),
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