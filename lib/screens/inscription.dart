import 'package:flutter/material.dart';

import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../widgets/logo_dtam.dart';

/// Écran d'inscription (deuxième écran du prototype Figma).
class EcranInscription extends StatefulWidget {
  const EcranInscription({super.key});

  @override
  State<EcranInscription> createState() => _EcranInscriptionState();
}

class _EcranInscriptionState extends State<EcranInscription> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _masquerMotDePasse = true;
  bool _conditionsAcceptees = false; // case "J'accepte les conditions"

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _motDePasseController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _sInscrire() {
    // 1. On vérifie tous les champs du formulaire
    if (!_formKey.currentState!.validate()) return;

    // 2. On vérifie que les conditions sont acceptées
    if (!_conditionsAcceptees) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous devez accepter les conditions d\'utilisation'),
          backgroundColor: AppColors.erreur,
        ),
      );
      return;
    }

    // 3. On crée le compte
    final reussi = donnees.inscrire(
      _nomController.text.trim(),
      _emailController.text,
      _motDePasseController.text,
    );

    if (reussi) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte créé ! Vous pouvez vous connecter.'),
          backgroundColor: AppColors.succes,
        ),
      );
      // On revient à la connexion en renvoyant l'e-mail
      // (cours : retourner des données à la page précédente avec Navigator.pop)
      Navigator.pop(context, _emailController.text.trim());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Un compte existe déjà avec cet e-mail'),
          backgroundColor: AppColors.erreur,
        ),
      );
    }
  }

  /// Petit titre au-dessus d'un champ (ex. : "NOM COMPLET")
  Widget _libelle(String texte) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(texte, style: const TextStyle(fontSize: 17, letterSpacing: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.menthe,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Flèche de retour (comme dans le Figma)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const LogoDtam(),

                    // ----- Nom complet -----
                    _libelle('NOM COMPLET'),
                    TextFormField(
                      controller: _nomController,
                      decoration: const InputDecoration(
                        hintText: 'Entrez votre nom complet',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ce champ est obligatoire';
                        }
                        return null;
                      },
                    ),

                    // ----- E-mail -----
                    _libelle('E-MAIL'),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Saisir votre adresse e-mail',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ce champ est obligatoire';
                        }
                        if (!value.contains('@')) {
                          return 'E-mail invalide';
                        }
                        return null;
                      },
                    ),

                    // ----- Mot de passe -----
                    _libelle('MOT DE PASSE (8 caractères min)'),
                    TextFormField(
                      controller: _motDePasseController,
                      obscureText: _masquerMotDePasse,
                      decoration: InputDecoration(
                        hintText: 'Saisir votre mot de passe',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _masquerMotDePasse ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _masquerMotDePasse = !_masquerMotDePasse;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 8) {
                          return 'Le mot de passe doit contenir au moins 8 caractères';
                        }
                        return null;
                      },
                    ),

                    // ----- Confirmation -----
                    _libelle('CONFIRMATION DU MOT DE PASSE'),
                    TextFormField(
                      controller: _confirmationController,
                      obscureText: _masquerMotDePasse,
                      decoration: const InputDecoration(
                        hintText: 'Veuillez saisir un mot de passe identique',
                      ),
                      validator: (value) {
                        if (value != _motDePasseController.text) {
                          return 'Les mots de passe ne sont pas identiques';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: _sInscrire,
                      child: const Text("S'INSCRIRE"),
                    ),
                    const SizedBox(height: 12),

                    // ----- Case à cocher des conditions -----
                    Row(
                      children: [
                        Checkbox(
                          value: _conditionsAcceptees,
                          activeColor: AppColors.marine,
                          onChanged: (valeur) {
                            setState(() {
                              _conditionsAcceptees = valeur ?? false;
                            });
                          },
                        ),
                        const Expanded(
                          child: Text(
                            'J\'accepte les conditions d\'utilisation et la politique de confidentialité',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ----- Retour à la connexion -----
                    const Center(
                      child: Text('J\'ai déjà un compte', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('SE CONNECTER'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}