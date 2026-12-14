import 'package:flutter/material.dart';

import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/logo_dtam.dart';
import 'achats.dart';
import 'bilan.dart';
import 'charges.dart';
import 'cloture.dart';
import 'connexion.dart';
import 'mes_donnees.dart';
import 'mon_compte.dart';
import 'rapports.dart';
import 'resultat.dart';
import 'stock.dart';
import 'taxes.dart';
import 'ventes.dart';

/// Écran d'accueil (troisième écran du Figma) : la grille des modules
/// et le menu du compte. Chaque tuile ouvre une partie de l'application.
class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  // "Plus d'options" affiche ou cache les modules Stock et Taxes
  bool _afficherPlusOptions = false;

  // Permet de faire défiler la grille automatiquement
  final _defilement = ScrollController();

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  /// Affiche ou cache Stock et Taxes, puis descend en bas de la grille
  void _basculerPlusOptions() {
    setState(() {
      _afficherPlusOptions = !_afficherPlusOptions;
    });
    if (_afficherPlusOptions) {
      // On attend que l'écran soit redessiné, puis on descend jusqu'aux nouvelles tuiles
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _defilement.animateTo(
          _defilement.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      });
    }
  }

  /// Ouvre un écran (navigation standard du cours : Navigator.push)
  /// Au retour, on rafraîchit l'accueil (ex. : le nom a changé dans Mon compte)
  Future<void> _ouvrir(Widget ecran) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ecran),
    );
    setState(() {});
  }

  /// Demande une confirmation puis revient à l'écran de connexion
  void _seDeconnecter() {
    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Déconnexion'),
          content: const Text('Voulez-vous vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(contextDialogue); // ferme la boîte de dialogue
                donnees.deconnecter();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const EcranConnexion()),
                );
              },
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
  }

  /// Une tuile de la grille : une carte blanche avec une icône et un titre
  Widget _tuile(String titre, IconData icone, Widget ecran) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: () => _ouvrir(ecran),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 48, color: AppColors.marine),
            const SizedBox(height: 8),
            Text(
              titre,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.marine,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nom = donnees.utilisateurConnecte?.nomComplet ?? '';

    // Les 6 modules du Figma
    final modules = [
      _tuile('ACHAT', Icons.shopping_cart_outlined, const EcranAchats()),
      _tuile('BILAN', Icons.balance, const EcranBilan()),
      _tuile('VENTE', Icons.handshake_outlined, const EcranVentes()),
      _tuile('RÉSULTAT', Icons.trending_up, const EcranResultat()),
      _tuile('FINANCES', Icons.account_balance_wallet_outlined, const EcranCharges()),
      _tuile('RAPPORTS', Icons.description_outlined, const EcranRapports()),
    ];

    // Les modules ajoutés par "Plus d'options"
    if (_afficherPlusOptions) {
      modules.add(_tuile('STOCK', Icons.inventory_2_outlined, const EcranStock()));
      modules.add(_tuile('TAXES', Icons.receipt_long_outlined, const EcranTaxes()));
            modules.add(_tuile('CLÔTURE', Icons.point_of_sale, const EcranCloture()));
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const LogoDtam(),

                  // ----- Compte : icône + menu (Mon compte, Mes données, Se déconnecter) -----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Bonjour $nom', style: const TextStyle(fontSize: 16)),
                      PopupMenuButton<String>(
                        icon: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AvatarUtilisateur(), // rond avec les initiales
                            Icon(Icons.keyboard_arrow_down, color: AppColors.bleuIcone),
                          ],
                        ),
                        onSelected: (choix) {
                          if (choix == 'compte') {
                            _ouvrir(const EcranMonCompte());
                          } else if (choix == 'donnees') {
                            _ouvrir(const EcranMesDonnees());
                          } else if (choix == 'deconnexion') {
                            _seDeconnecter();
                          }
                        },
                        itemBuilder: (context) => const <PopupMenuEntry<String>>[
                          PopupMenuItem(
                            value: 'compte',
                            child: ListTile(
                              leading: Icon(Icons.account_box_outlined, color: AppColors.bleuIcone),
                              title: Text('Mon compte'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'donnees',
                            child: ListTile(
                              leading: Icon(Icons.folder_outlined, color: AppColors.bleuIcone),
                              title: Text('Mes données'),
                            ),
                          ),
                          PopupMenuDivider(),
                          PopupMenuItem(
                            value: 'deconnexion',
                            child: ListTile(
                              leading: Icon(Icons.logout, color: AppColors.bleuIcone),
                              title: Text('Se déconnecter'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ----- Grille des modules (GridView.count, vu en cours) -----
                  Expanded(
                    child: GridView.count(
                      controller: _defilement,
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.5,
                      children: modules,
                    ),
                  ),

                  // ----- Plus d'options -----
                  TextButton.icon(
                    onPressed: _basculerPlusOptions,
                    iconAlignment: IconAlignment.end,
                    icon: Icon(
                      _afficherPlusOptions ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: AppColors.bleuIcone,
                      size: 30,
                    ),
                    label: Text(
                      _afficherPlusOptions ? 'Moins d\'options' : 'Plus d\'options',
                      style: const TextStyle(fontSize: 20, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}