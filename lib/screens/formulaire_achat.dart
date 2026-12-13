import 'package:flutter/material.dart';

import '../models/achat.dart';
import '../outils/format.dart';
import '../outils/taxes.dart';
import '../outils/validateurs.dart';
import '../services/donnees.dart';
import '../widgets/champ_date.dart';

/// Formulaire pour ajouter un achat, ou pour le modifier si on en reçoit un.
class EcranFormulaireAchat extends StatefulWidget {
  final Achat? achat; // null = ajout, sinon = modification

  const EcranFormulaireAchat({super.key, this.achat});

  @override
  State<EcranFormulaireAchat> createState() => _EcranFormulaireAchatState();
}

class _EcranFormulaireAchatState extends State<EcranFormulaireAchat> {
  final _formKey = GlobalKey<FormState>();
  final _fournisseurController = TextEditingController();
  final _quantiteController = TextEditingController();
  final _prixController = TextEditingController();
  int? _produitId; // le produit choisi dans la liste déroulante
  DateTime _date = DateTime.now();

  bool get _modification => widget.achat != null;

  @override
  void initState() {
    super.initState();
    final a = widget.achat;
    if (a != null) {
      _produitId = a.produitId;
      _fournisseurController.text = a.fournisseur;
      _quantiteController.text = a.quantite.toString();
      _prixController.text = a.prixUnitaire.toString();
      _date = a.date;
    }
  }

  @override
  void dispose() {
    _fournisseurController.dispose();
    _quantiteController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  /// En modification : réduire l'achat ne doit pas rendre le stock négatif
  /// (on ne peut pas "désacheter" une marchandise déjà vendue).
  String? _verifierStock() {
    if (!_modification) return null;
    final ancien = widget.achat!;
    final ancienProduit = donnees.trouverProduit(ancien.produitId);
    if (ancienProduit == null) return null;

    final nouvelleQuantite = int.tryParse(_quantiteController.text.trim()) ?? 0;
    int stockApres = donnees.stockFinal(ancienProduit) - ancien.quantite;
    if (_produitId == ancien.produitId) stockApres += nouvelleQuantite;

    if (stockApres < 0) {
      return 'Impossible : une partie de cette marchandise a déjà été vendue';
    }
    return null;
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;

    final achat = Achat(
      id: _modification ? widget.achat!.id : donnees.nouvelId(),
      produitId: _produitId!,
      fournisseur: _fournisseurController.text.trim(),
      quantite: int.parse(_quantiteController.text.trim()),
      prixUnitaire: lireNombre(_prixController.text)!,
      date: _date,
    );

    if (_modification) {
      donnees.modifierAchat(achat);
    } else {
      donnees.ajouterAchat(achat);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_modification ? 'Achat modifié' : 'Achat enregistré')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Montants calculés en direct pendant la saisie
    final quantite = int.tryParse(_quantiteController.text.trim()) ?? 0;
    final prix = lireNombre(_prixController.text) ?? 0;
    final montantHT = quantite * prix;
    final tvh = Taxes.calculerTvh(montantHT);

    return Scaffold(
      appBar: AppBar(title: Text(_modification ? 'Modifier l\'achat' : 'Nouvel achat')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: donnees.produits.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Ajoutez d\'abord un produit dans le stock.',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Liste déroulante des produits du stock
                        DropdownButtonFormField<int>(
                          initialValue: _produitId,
                          decoration: const InputDecoration(labelText: 'Produit'),
                          items: donnees.produits.map((p) {
                            return DropdownMenuItem<int>(value: p.id, child: Text(p.nom));
                          }).toList(),
                          onChanged: (id) {
                            setState(() {
                              _produitId = id;
                              // On propose le prix d'achat habituel du produit
                              final produit = donnees.trouverProduit(id!);
                              if (produit != null && _prixController.text.isEmpty) {
                                _prixController.text = produit.prixAchat.toString();
                              }
                            });
                          },
                          validator: (id) => id == null ? 'Choisissez un produit' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _fournisseurController,
                          decoration: const InputDecoration(
                            labelText: 'Fournisseur',
                            hintText: 'Ex. : Grossiste Ali',
                          ),
                          validator: validerObligatoire,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _quantiteController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Quantité'),
                          onChanged: (_) => setState(() {}), // met à jour le total
                          validator: (valeur) {
                            final erreur = validerEntier(valeur, minimum: 1);
                            if (erreur != null) return erreur;
                            return _verifierStock();
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _prixController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Prix unitaire (\$, avant taxes)',
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: validerMontant,
                        ),
                        const SizedBox(height: 16),
                        ChampDate(
                          libelle: 'Date de l\'achat',
                          date: _date,
                          onChanged: (nouvelleDate) {
                            setState(() {
                              _date = nouvelleDate ?? DateTime.now();
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // ----- Total calculé automatiquement -----
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Montant avant taxes : ${formatMontant(montantHT)}'),
                                Text('TVH (13 %) : ${formatMontant(tvh)}'),
                                Text(
                                  'Total à payer : ${formatMontant(montantHT + tvh)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _enregistrer,
                          child: const Text('ENREGISTRER'),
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