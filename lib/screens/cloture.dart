import 'package:flutter/material.dart';

import '../models/produit.dart';
import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../widgets/champ_date.dart';
import '../widgets/ligne_montant.dart';

/// Écran de clôture de la journée : ce que le gérant doit savoir à la fermeture
/// (caisse, dépenses, produits vendus, produits à commander ou à retirer).
class EcranCloture extends StatefulWidget {
  const EcranCloture({super.key});

  @override
  State<EcranCloture> createState() => _EcranClotureState();
}

class _EcranClotureState extends State<EcranCloture> {
  DateTime _jour = DateTime.now(); // la journée affichée (aujourd'hui par défaut)

  // Si le stock d'un produit est à ce niveau ou en dessous, il faut recommander
  static const int seuilStockBas = 5;

  bool _memeJour(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Titre d'une section avec son icône
  Widget _titre(String texte, IconData icone) {
    return Row(
      children: [
        Icon(icone, color: AppColors.marine),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texte, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  /// Une carte blanche avec un contenu en colonne
  Widget _carte(List<Widget> enfants) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: enfants),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ----- Les opérations de la journée choisie -----
    final ventesDuJour = donnees.ventes.where((v) => _memeJour(v.date, _jour)).toList();
    final achatsDuJour = donnees.achats.where((a) => _memeJour(a.date, _jour)).toList();
    final chargesDuJour = donnees.charges.where((c) => _memeJour(c.date, _jour)).toList();

    // ----- La caisse -----
    double totalHT = 0;
    double tvhPercue = 0;
    double benefice = 0;
    final quantitesVendues = <int, int>{}; // id du produit -> quantité vendue
    final montantsVendus = <int, double>{}; // id du produit -> montant vendu
    for (final v in ventesDuJour) {
      totalHT += v.montantHT;
      tvhPercue += v.tvh;
      final p = donnees.trouverProduit(v.produitId);
      if (p != null) benefice += v.quantite * (v.prixUnitaire - p.prixAchat);
      quantitesVendues[v.produitId] = (quantitesVendues[v.produitId] ?? 0) + v.quantite;
      montantsVendus[v.produitId] = (montantsVendus[v.produitId] ?? 0) + v.montantHT;
    }
    final encaisse = totalHT + tvhPercue; // argent reçu des clients, taxes comprises

    // ----- Les dépenses (taxes comprises) -----
    double achatsTTC = 0;
    for (final a in achatsDuJour) {
      achatsTTC += a.montantTTC;
    }
    double chargesTTC = 0;
    for (final c in chargesDuJour) {
      chargesTTC += c.montant + c.tvh;
    }
    final solde = encaisse - achatsTTC - chargesTTC;

    // ----- Les produits à commander ou à surveiller -----
    final List<Produit> aCommander = donnees.produits
        .where((p) => !p.estExpire && donnees.stockFinal(p) <= seuilStockBas)
        .toList();
    final List<Produit> aSurveiller = donnees.produits
        .where((p) => (p.estExpire || p.expireBientot) && donnees.stockFinal(p) > 0)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Clôture de la journée')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ChampDate(
                libelle: 'Journée',
                date: _jour,
                onChanged: (nouvelleDate) {
                  setState(() {
                    _jour = nouvelleDate ?? DateTime.now();
                  });
                },
              ),
              const SizedBox(height: 12),

              // ----- 1. La caisse -----
              _carte([
                _titre('Caisse', Icons.point_of_sale),
                const Divider(),
                Text('${ventesDuJour.length} vente(s)'),
                LigneMontant('Ventes avant taxes', totalHT),
                LigneMontant('TVH perçue', tvhPercue),
                const Divider(),
                LigneMontant('Argent attendu en caisse', encaisse,
                    gras: true, couleur: AppColors.marine),
                LigneMontant('Bénéfice sur les ventes du jour', benefice,
                    couleur: benefice >= 0 ? AppColors.succes : AppColors.erreur),
              ]),
              const SizedBox(height: 12),

              // ----- 2. Les dépenses -----
              _carte([
                _titre('Dépenses du jour', Icons.payments),
                const Divider(),
                LigneMontant('Achats (${achatsDuJour.length})', achatsTTC),
                LigneMontant('Charges (${chargesDuJour.length})', chargesTTC),
                const Divider(),
                LigneMontant('Solde de la journée (entrées - sorties)', solde,
                    gras: true, couleur: solde >= 0 ? AppColors.succes : AppColors.erreur),
              ]),
              const SizedBox(height: 12),

              // ----- 3. Les produits vendus -----
              _carte([
                _titre('Produits vendus', Icons.shopping_bag),
                const Divider(),
                if (quantitesVendues.isEmpty) const Text('Aucune vente ce jour-là.'),
                ...quantitesVendues.entries.map((e) {
                  final p = donnees.trouverProduit(e.key);
                  return LigneMontant(
                    '${p?.nom ?? 'Produit supprimé'} x ${e.value}',
                    montantsVendus[e.key] ?? 0,
                  );
                }),
              ]),
              const SizedBox(height: 12),

              // ----- 4. Les produits à commander -----
              _carte([
                _titre('À commander (stock de $seuilStockBas ou moins)', Icons.add_shopping_cart),
                const Divider(),
                if (aCommander.isEmpty) const Text('Aucun produit en rupture. 👍'),
                ...aCommander.map((p) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.warning, color: AppColors.alerte),
                    title: Text(p.nom),
                    trailing: Text(
                      'Stock : ${donnees.stockFinal(p)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }),
              ]),
              const SizedBox(height: 12),

              // ----- 5. Les produits à retirer ou à mettre en promotion -----
              _carte([
                _titre('À retirer ou à mettre en promotion', Icons.event_busy),
                const Divider(),
                if (aSurveiller.isEmpty) const Text('Aucun produit proche de l\'expiration.'),
                ...aSurveiller.map((p) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      p.estExpire ? Icons.dangerous : Icons.schedule,
                      color: p.estExpire ? AppColors.erreur : AppColors.alerte,
                    ),
                    title: Text(p.nom),
                    subtitle: Text(
                      p.estExpire
                          ? 'Expiré : à retirer de la vente'
                          : 'Expire dans ${p.joursAvantExpiration()} jours : promotion conseillée',
                    ),
                    trailing: Text('Stock : ${donnees.stockFinal(p)}'),
                  );
                }),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}