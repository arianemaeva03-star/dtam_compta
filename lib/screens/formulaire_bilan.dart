import 'package:flutter/material.dart';

import '../models/element_bilan.dart';
import '../outils/validateurs.dart';
import '../services/donnees.dart';

/// Formulaire pour ajouter un bien (actif) ou une dette (passif) au bilan,
/// ou pour le modifier si on en reçoit un.
class EcranFormulaireBilan extends StatefulWidget {
  final ElementBilan? element; // null = ajout, sinon = modification

  const EcranFormulaireBilan({super.key, this.element});

  @override
  State<EcranFormulaireBilan> createState() => _EcranFormulaireBilanState();
}

class _EcranFormulaireBilanState extends State<EcranFormulaireBilan> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _montantController = TextEditingController();
  TypeBilan _type = TypeBilan.actif;

  bool get _modification => widget.element != null;

  @override
  void initState() {
    super.initState();
    final e = widget.element;
    if (e != null) {
      _nomController.text = e.nom;
      _montantController.text = e.montant.toString();
      _type = e.type;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _montantController.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;

    final element = ElementBilan(
      id: _modification ? widget.element!.id : donnees.nouvelId(),
      nom: _nomController.text.trim(),
      type: _type,
      montant: lireNombre(_montantController.text)!,
    );

    if (_modification) {
      donnees.modifierElementBilan(element);
    } else {
      donnees.ajouterElementBilan(element);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_modification ? 'Élément modifié' : 'Élément ajouté au bilan')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modification ? 'Modifier l\'élément' : 'Nouvel élément du bilan')),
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
                  // Choix : un bien (actif) ou une dette (passif)
                  SegmentedButton<TypeBilan>(
                    segments: const [
                      ButtonSegment(
                        value: TypeBilan.actif,
                        label: Text('Un bien (actif)'),
                        icon: Icon(Icons.add_business),
                      ),
                      ButtonSegment(
                        value: TypeBilan.passif,
                        label: Text('Une dette (passif)'),
                        icon: Icon(Icons.money_off),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (choix) {
                      setState(() {
                        _type = choix.first;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nomController,
                    decoration: InputDecoration(
                      labelText: 'Nom',
                      hintText: _type == TypeBilan.actif
                          ? 'Ex. : Camion de livraison, argent en banque'
                          : 'Ex. : Emprunt bancaire, facture fournisseur',
                    ),
                    validator: validerObligatoire,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _montantController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Valeur (\$)'),
                    validator: validerMontant,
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