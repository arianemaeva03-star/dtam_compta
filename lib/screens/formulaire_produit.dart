import 'package:flutter/material.dart';

import '../models/produit.dart';
import '../services/donnees.dart';
import '../outils/validateurs.dart';
import '../widgets/champ_date.dart';

/// Formulaire pour ajouter un produit, ou pour le modifier si on en reçoit un.
class EcranFormulaireProduit extends StatefulWidget {
  final Produit? produit; // null = ajout, sinon = modification

  const EcranFormulaireProduit({super.key, this.produit});

  @override
  State<EcranFormulaireProduit> createState() => _EcranFormulaireProduitState();
}

class _EcranFormulaireProduitState extends State<EcranFormulaireProduit> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prixAchatController = TextEditingController();
  final _prixVenteController = TextEditingController();
  final _stockController = TextEditingController();
  DateTime? _dateExpiration;

  bool get _modification => widget.produit != null;

  @override
  void initState() {
    super.initState();
    // En modification, on remplit les champs avec les valeurs du produit
    final p = widget.produit;
    if (p != null) {
      _nomController.text = p.nom;
      _prixAchatController.text = p.prixAchat.toString();
      _prixVenteController.text = p.prixVente.toString();
      _stockController.text = p.stockInitial.toString();
      _dateExpiration = p.dateExpiration;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prixAchatController.dispose();
    _prixVenteController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;

    final produit = Produit(
      // En modification, on garde le même id ; sinon, on en crée un nouveau
      id: _modification ? widget.produit!.id : donnees.nouvelId(),
      nom: _nomController.text.trim(),
      prixAchat: lireNombre(_prixAchatController.text)!,
      prixVente: lireNombre(_prixVenteController.text)!,
      stockInitial: int.parse(_stockController.text.trim()),
      dateExpiration: _dateExpiration,
    );

    if (_modification) {
      donnees.modifierProduit(produit);
    } else {
      donnees.ajouterProduit(produit);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_modification ? 'Produit modifié' : 'Produit ajouté')),
    );
    Navigator.pop(context); // retour à la liste
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modification ? 'Modifier le produit' : 'Nouveau produit'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du produit',
                      hintText: 'Ex. : Riz 25 kg',
                    ),
                    validator: validerObligatoire,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _prixAchatController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Prix d\'achat unitaire (\$, avant taxes)',
                    ),
                    validator: validerMontant,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _prixVenteController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Prix de vente unitaire (\$, avant taxes)',
                    ),
                    validator: validerMontant,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock initial (quantité)',
                    ),
                    validator: (valeur) => validerEntier(valeur, minimum: 0),
                  ),
                  const SizedBox(height: 16),
                  // Calendrier pour la date d'expiration (facultative)
                  ChampDate(
                    libelle: 'Date d\'expiration (facultative)',
                    date: _dateExpiration,
                    optionnel: true,
                    onChanged: (nouvelleDate) {
                      setState(() {
                        _dateExpiration = nouvelleDate;
                      });
                    },
                  ),
                  const SizedBox(height: 30),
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