import 'package:flutter/material.dart';

import '../outils/validateurs.dart';
import '../services/donnees.dart';
import '../widgets/avatar_utilisateur.dart';

/// Écran Mon compte : modifier le profil et le mot de passe.
class EcranMonCompte extends StatefulWidget {
  const EcranMonCompte({super.key});

  @override
  State<EcranMonCompte> createState() => _EcranMonCompteState();
}

class _EcranMonCompteState extends State<EcranMonCompte> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _entrepriseController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _motDePasseController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // On remplit les champs avec le profil de l'utilisateur connecté
    final u = donnees.utilisateurConnecte!;
    _nomController.text = u.nomComplet;
    _entrepriseController.text = u.nomEntreprise;
    _telephoneController.text = u.telephone;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _entrepriseController.dispose();
    _telephoneController.dispose();
    _motDePasseController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;

    final u = donnees.utilisateurConnecte!;
    u.nomComplet = _nomController.text.trim();
    u.nomEntreprise = _entrepriseController.text.trim();
    u.telephone = _telephoneController.text.trim();
    // Le mot de passe change seulement si un nouveau a été saisi
    if (_motDePasseController.text.isNotEmpty) {
      u.motDePasse = _motDePasseController.text;
    }
    donnees.sauvegarder(); // on enregistre le profil modifié
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil mis à jour')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final u = donnees.utilisateurConnecte!;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon compte')),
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
                  const Center(child: AvatarUtilisateur(rayon: 40)),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(u.email, style: const TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: 'Nom complet'),
                    validator: validerObligatoire,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _entrepriseController,
                    decoration: const InputDecoration(labelText: 'Nom de l\'entreprise'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _telephoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Changer le mot de passe (facultatif)',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _motDePasseController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Nouveau mot de passe'),
                    validator: (valeur) {
                      if (valeur == null || valeur.isEmpty) return null; // pas de changement
                      if (valeur.length < 8) {
                        return 'Le mot de passe doit contenir au moins 8 caractères';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmationController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Confirmation'),
                    validator: (valeur) {
                      if (valeur != _motDePasseController.text) {
                        return 'Les mots de passe ne sont pas identiques';
                      }
                      return null;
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