import 'package:flutter/material.dart';

import '../models/charge.dart';
import '../outils/format.dart';
import '../outils/taxes.dart';
import '../outils/validateurs.dart';
import '../services/donnees.dart';
import '../widgets/champ_date.dart';

/// Formulaire pour ajouter une charge, ou pour la modifier si on en reçoit une.
class EcranFormulaireCharge extends StatefulWidget {
  final Charge? charge; // null = ajout, sinon = modification

  const EcranFormulaireCharge({super.key, this.charge});

  @override
  State<EcranFormulaireCharge> createState() => _EcranFormulaireChargeState();
}

class _EcranFormulaireChargeState extends State<EcranFormulaireCharge> {
  final _formKey = GlobalKey<FormState>();
  final _libelleController = TextEditingController();
  final _montantController = TextEditingController();
  String _categorie = categoriesCharges.first;
  bool _taxable = true; // la charge contient-elle de la TVH ?
  DateTime _date = DateTime.now();

  bool get _modification => widget.charge != null;

  @override
  void initState() {
    super.initState();
    final c = widget.charge;
    if (c != null) {
      _libelleController.text = c.libelle;
      _montantController.text = c.montant.toString();
      _categorie = c.categorie;
      _taxable = c.taxable;
      _date = c.date;
    }
  }

  @override
  void dispose() {
    _libelleController.dispose();
    _montantController.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;

    final charge = Charge(
      id: _modification ? widget.charge!.id : donnees.nouvelId(),
      libelle: _libelleController.text.trim(),
      categorie: _categorie,
      montant: lireNombre(_montantController.text)!,
      taxable: _taxable,
      date: _date,
    );

    if (_modification) {
      donnees.modifierCharge(charge);
    } else {
      donnees.ajouterCharge(charge);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_modification ? 'Charge modifiée' : 'Charge enregistrée')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // TVH calculée en direct
    final montant = lireNombre(_montantController.text) ?? 0;
    final tvh = _taxable ? Taxes.calculerTvh(montant) : 0.0;

    return Scaffold(
      appBar: AppBar(title: Text(_modification ? 'Modifier la charge' : 'Nouvelle charge')),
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
                    controller: _libelleController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Ex. : Loyer de décembre',
                    ),
                    validator: validerObligatoire,
                  ),
                  const SizedBox(height: 16),

                  // Liste déroulante des catégories
                  DropdownButtonFormField<String>(
                    initialValue: _categorie,
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                    items: categoriesCharges.map((cat) {
                      return DropdownMenuItem<String>(value: cat, child: Text(cat));
                    }).toList(),
                    onChanged: (cat) {
                      setState(() {
                        _categorie = cat!;
                        // Les salaires n'ont pas de TVH
                        if (_categorie == 'Salaires') _taxable = false;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _montantController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Montant (\$, avant taxes)',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: validerMontant,
                  ),
                  const SizedBox(height: 8),

                  // Interrupteur : la charge contient-elle de la TVH ?
                  SwitchListTile(
                    title: const Text('Soumise à la TVH'),
                    subtitle: const Text('Ex. : loyer commercial, électricité (pas les salaires)'),
                    value: _taxable,
                    onChanged: (valeur) {
                      setState(() {
                        _taxable = valeur;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  ChampDate(
                    libelle: 'Date de la charge',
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
                          Text('Montant avant taxes : ${formatMontant(montant)}'),
                          Text('TVH (13 %) : ${formatMontant(tvh)}'),
                          Text(
                            'Total payé : ${formatMontant(montant + tvh)}',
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