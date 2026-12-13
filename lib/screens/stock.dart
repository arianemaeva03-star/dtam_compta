import 'package:flutter/material.dart';

import '../models/produit.dart';
import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../outils/format.dart';
import 'formulaire_produit.dart';

/// Écran du stock : la liste des produits, avec les alertes d'expiration.
class EcranStock extends StatefulWidget {
  const EcranStock({super.key});

  @override
  State<EcranStock> createState() => _EcranStockState();
}

class _EcranStockState extends State<EcranStock> {
  /// Ouvre le formulaire (ajout si produit est null, sinon modification)
  Future<void> _ouvrirFormulaire([Produit? produit]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireProduit(produit: produit)),
    );
    setState(() {}); // au retour, on rafraîchit la liste
  }

  /// Demande une confirmation avant de supprimer
  void _supprimer(Produit produit) {
    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Supprimer le produit'),
          content: Text('Voulez-vous supprimer « ${produit.nom} » ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(contextDialogue);
                final reussi = donnees.supprimerProduit(produit.id);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(reussi
                        ? 'Produit supprimé'
                        : 'Impossible : ce produit est utilisé dans des achats ou des ventes'),
                    backgroundColor: reussi ? null : AppColors.erreur,
                  ),
                );
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  /// Rouge = expiré, orange = expire bientôt, vert = pas de problème
  Color _couleur(Produit p) {
    if (p.estExpire) return AppColors.erreur;
    if (p.expireBientot) return AppColors.alerte;
    return AppColors.succes;
  }

  /// Texte qui décrit l'état du produit
  String _etat(Produit p) {
    if (p.dateExpiration == null) return 'Pas de date d\'expiration';
    final date = formatDate(p.dateExpiration!);
    if (p.estExpire) return 'EXPIRÉ le $date : à retirer de la vente';
    if (p.expireBientot) return 'Expire dans ${p.joursAvantExpiration()} jours ($date)';
    return 'Expire le $date';
  }

  /// Ordre d'affichage : expirés d'abord, puis ceux qui expirent bientôt
  int _priorite(Produit p) {
    if (p.estExpire) return 0;
    if (p.expireBientot) return 1;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final produits = [...donnees.produits]; // copie de la liste, pour la trier
    produits.sort((a, b) => _priorite(a).compareTo(_priorite(b)));
    final nbAlertes = produits.where((p) => p.estExpire || p.expireBientot).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Stock')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        tooltip: 'Ajouter un produit',
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // ----- Résumé du stock -----
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Valeur du stock : ${formatMontant(Calculs.valeurStock())}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text('${produits.length} produits'),
                      if (nbAlertes > 0)
                        Text(
                          '⚠ $nbAlertes produit(s) à surveiller',
                          style: const TextStyle(
                            color: AppColors.alerte,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ----- Liste des produits (ListView.builder, vu en cours) -----
              Expanded(
                child: produits.isEmpty
                    ? const Center(child: Text('Aucun produit. Appuyez sur + pour en ajouter.'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: produits.length,
                        itemBuilder: (context, index) {
                          final p = produits[index];
                          final couleur = _couleur(p);
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: ListTile(
                              // Le chiffre dans le rond = stock final
                              leading: CircleAvatar(
                                backgroundColor: couleur,
                                child: Text(
                                  '${donnees.stockFinal(p)}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                p.nom,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Stock final : ${donnees.stockFinal(p)} '
                                    '(initial ${p.stockInitial} + achetés ${donnees.quantiteAchetee(p.id)} '
                                    '- vendus ${donnees.quantiteVendue(p.id)})',
                                  ),
                                  Text(
                                    'Achat : ${formatMontant(p.prixAchat)} • Vente : ${formatMontant(p.prixVente)}',
                                  ),
                                  Text(
                                    _etat(p),
                                    style: TextStyle(color: couleur, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    tooltip: 'Modifier',
                                    onPressed: () => _ouvrirFormulaire(p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.erreur),
                                    tooltip: 'Supprimer',
                                    onPressed: () => _supprimer(p),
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