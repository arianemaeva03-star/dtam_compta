import 'package:flutter/material.dart';

import '../services/calculs.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../widgets/ligne_montant.dart';
import 'connexion.dart';

/// Écran Mes données : un résumé de tout ce qui est enregistré dans l'application.
class EcranMesDonnees extends StatelessWidget {
  const EcranMesDonnees({super.key});

  /// Une ligne avec une icône, un titre et un nombre
  Widget _compteur(IconData icone, String titre, int nombre) {
    return ListTile(
      leading: Icon(icone, color: AppColors.bleuIcone),
      title: Text(titre),
      trailing: Text(
        '$nombre',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Remet les données d'exemple, après confirmation, puis retourne à la connexion
  void _reinitialiser(BuildContext context) {
    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Réinitialiser les données'),
          content: const Text(
            'Toutes vos données seront effacées et remplacées par les données d\'exemple. '
            'Voulez-vous continuer ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(contextDialogue);
                await donnees.reinitialiser();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Données réinitialisées')),
                );
                // On retourne à la connexion et on ferme tous les autres écrans
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const EcranConnexion()),
                  (route) => false,
                );
              },
              child: const Text('Réinitialiser'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = donnees.utilisateurConnecte!;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes données')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ----- L'entreprise -----
              Card(
                child: ListTile(
                  leading: const Icon(Icons.store, color: AppColors.marine, size: 40),
                  title: Text(
                    u.nomEntreprise.isEmpty ? 'Mon entreprise' : u.nomEntreprise,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${u.nomComplet} • ${u.email}'),
                ),
              ),
              const SizedBox(height: 12),

              // ----- Nombre d'enregistrements -----
              Card(
                child: Column(
                  children: [
                    _compteur(Icons.inventory_2, 'Produits en stock', donnees.produits.length),
                    _compteur(Icons.shopping_cart, 'Achats', donnees.achats.length),
                    _compteur(Icons.sell, 'Ventes', donnees.ventes.length),
                    _compteur(Icons.receipt, 'Charges', donnees.charges.length),
                    _compteur(Icons.balance, 'Éléments du bilan', donnees.elementsBilan.length),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ----- Chiffres clés -----
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chiffres clés',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      LigneMontant('Chiffre d\'affaires', Calculs.chiffreAffaires()),
                      LigneMontant('Résultat net', Calculs.resultatNet()),
                      LigneMontant('TVH à remettre', Calculs.tvhARemettre()),
                      LigneMontant('Valeur du stock', Calculs.valeurStock()),
                      LigneMontant('Capitaux propres', Calculs.capitauxPropres(), gras: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ----- Sauvegarde -----
              const Text(
                'Vos données sont sauvegardées automatiquement sur cet appareil.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _reinitialiser(context),
                icon: const Icon(Icons.restart_alt, color: AppColors.erreur),
                label: const Text(
                  'Réinitialiser les données d\'exemple',
                  style: TextStyle(color: AppColors.erreur),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}