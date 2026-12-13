import 'package:flutter/material.dart';

import '../models/vente.dart';
import '../outils/format.dart';
import '../outils/taxes.dart';
import '../outils/validateurs.dart';
import '../services/donnees.dart';
import '../widgets/champ_date.dart';

/// Formulaire pour ajouter une vente, ou pour la modifier si on en reçoit une.
class EcranFormulaireVente extends StatefulWidget {
  final Vente? vente; // null = ajout, sinon = modification

  const EcranFormulaireVente({super.key, this.vente});

  @override
  State<EcranFormulaireVente> createState() => _EcranFormulaireVenteState();
}

class _EcranFormulaireVenteState extends State<EcranFormulaireVente> {
  final _formKey = GlobalKey<FormState>();
  final _clientController = TextEditingController();
  final _clientFocus = FocusNode(); // nécessaire pour les suggestions
  final _quantiteController = TextEditingController();
  final _prixController = TextEditingController();
  int? _produitId; // le produit choisi dans la liste déroulante
  DateTime _date = DateTime.now();

  bool get _modification => widget.vente != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vente;
    if (v != null) {
      _produitId = v.produitId;
      _clientController.text = v.client;
      _quantiteController.text = v.quantite.toString();
      _prixController.text = v.prixUnitaire.toString();
      _date = v.date;
    }
  }

  @override
  void dispose() {
    _clientController.dispose();
    _clientFocus.dispose();
    _quantiteController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  /// Quantité qu'on peut vendre pour le produit choisi.
  /// En modification, la quantité de cette vente est "rendue" au stock.
  int _stockDisponible() {
    if (_produitId == null) return 0;
    final produit = donnees.trouverProduit(_produitId!);
    if (produit == null) return 0;
    int disponible = donnees.stockFinal(produit);
    if (_modification && widget.vente!.produitId == _produitId) {
      disponible += widget.vente!.quantite;
    }
    return disponible;
  }

  /// Vérifie qu'on ne vend pas plus que le stock
  String? _validerQuantite(String? valeur) {
    final erreur = validerEntier(valeur, minimum: 1);
    if (erreur != null) return erreur;
    final quantite = int.parse(valeur!.trim());
    final disponible = _stockDisponible();
    if (quantite > disponible) {
      return 'Stock insuffisant : il reste seulement $disponible unité(s)';
    }
    return null;
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;

    final vente = Vente(
      id: _modification ? widget.vente!.id : donnees.nouvelId(),
      produitId: _produitId!,
      client: _clientController.text.trim(),
      quantite: int.parse(_quantiteController.text.trim()),
      prixUnitaire: lireNombre(_prixController.text)!,
      date: _date,
    );

    if (_modification) {
      donnees.modifierVente(vente);
    } else {
      donnees.ajouterVente(vente);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_modification ? 'Vente modifiée' : 'Vente enregistrée')),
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
    final produit = _produitId == null ? null : donnees.trouverProduit(_produitId!);
    final benefice = produit == null ? 0.0 : quantite * (prix - produit.prixAchat);

    return Scaffold(
      appBar: AppBar(title: Text(_modification ? 'Modifier la vente' : 'Nouvelle vente')),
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
                        // Liste déroulante : les produits expirés ne peuvent pas être choisis
                        DropdownButtonFormField<int>(
                          initialValue: _produitId,
                          decoration: const InputDecoration(labelText: 'Produit'),
                          items: donnees.produits.map((p) {
                            return DropdownMenuItem<int>(
                              value: p.id,
                              enabled: !p.estExpire,
                              child: Text(
                                p.estExpire
                                    ? '${p.nom} (expiré)'
                                    : '${p.nom} (stock : ${donnees.stockFinal(p)})',
                              ),
                            );
                          }).toList(),
                          onChanged: (id) {
                            setState(() {
                              _produitId = id;
                              // On propose le prix de vente habituel du produit
                              final choisi = donnees.trouverProduit(id!);
                              if (choisi != null && _prixController.text.isEmpty) {
                                _prixController.text = choisi.prixVente.toString();
                              }
                            });
                          },
                          validator: (id) => id == null ? 'Choisissez un produit' : null,
                        ),
                        const SizedBox(height: 16),

                        // Client : nouveau nom ou client déjà enregistré
                        RawAutocomplete<String>(
                          textEditingController: _clientController,
                          focusNode: _clientFocus,
                          optionsBuilder: (saisie) {
                            final clients = donnees.ventes.map((v) => v.client).toSet().toList();
                            clients.sort();
                            final texte = saisie.text.toLowerCase();
                            return clients.where((c) => c.toLowerCase().contains(texte));
                          },
                          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                            return TextFormField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: const InputDecoration(
                                labelText: 'Client',
                                hintText: 'Choisissez ou écrivez un nom',
                                suffixIcon: Icon(Icons.arrow_drop_down),
                              ),
                              validator: validerObligatoire,
                            );
                          },
                          optionsViewBuilder: (context, onSelected, options) {
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 200, maxWidth: 410),
                                  child: ListView(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    children: options.map((c) {
                                      return ListTile(
                                        title: Text(c),
                                        onTap: () => onSelected(c),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _quantiteController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Quantité',
                            helperText: _produitId == null
                                ? null
                                : 'Disponible : ${_stockDisponible()}',
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: _validerQuantite,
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
                          libelle: 'Date de la vente',
                          date: _date,
                          onChanged: (nouvelleDate) {
                            setState(() {
                              _date = nouvelleDate ?? DateTime.now();
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // ----- Totaux calculés automatiquement -----
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Montant avant taxes : ${formatMontant(montantHT)}'),
                                Text('TVH perçue (13 %) : ${formatMontant(tvh)}'),
                                Text(
                                  'Total payé par le client : ${formatMontant(montantHT + tvh)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                Text('Bénéfice sur cette vente : ${formatMontant(benefice)}'),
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