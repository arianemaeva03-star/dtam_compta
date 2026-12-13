import 'package:flutter/material.dart';

import '../services/donnees.dart';
import '../theme/app_colors.dart';
import '../widgets/logo_dtam.dart';
import 'inscription.dart';

/// Écran de connexion (premier écran du prototype Figma).
/// C'est un StatefulWidget car l'œil change l'état du mot de passe (masqué / visible).
class EcranConnexion extends StatefulWidget {
  const EcranConnexion({super.key});

  @override
  State<EcranConnexion> createState() => _EcranConnexionState();
}

class _EcranConnexionState extends State<EcranConnexion> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();
  bool _masquerMotDePasse = true;

  @override
  void dispose() {
    // On libère les contrôleurs quand l'écran est fermé
    _emailController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  /// Vérifie le formulaire puis l'email et le mot de passe
  void _seConnecter() {
    if (_formKey.currentState!.validate()) {
      final reussi = donnees.connecter(
        _emailController.text,
        _motDePasseController.text,
      );

      if (reussi) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bienvenue ${donnees.utilisateurConnecte!.nomComplet} !'),
          ),
        );
        // Étape 6 : ici, on ira vers l'écran d'accueil.
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('E-mail ou mot de passe incorrect'),
            backgroundColor: AppColors.erreur,
          ),
        );
      }
    }
  }
  /// Ouvre l'inscription et récupère l'email du nouveau compte au retour
  Future<void> _allerInscription() async {
    final email = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const EcranInscription()),
    );
    if (email != null) {
      _emailController.text = email; // on pré-remplit l'e-mail
    }
  }
  /// Boîte de dialogue pour choisir un nouveau mot de passe
  void _reinitialiserMotDePasse() {
    final emailCtrl = TextEditingController(text: _emailController.text);
    final nouveauCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (contextDialogue) {
        return AlertDialog(
          title: const Text('Réinitialiser le mot de passe'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'E-mail'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nouveauCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nouveau mot de passe (8 caractères min)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialogue),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                String message;
                if (nouveauCtrl.text.length < 8) {
                  message = 'Le mot de passe doit contenir au moins 8 caractères';
                } else if (donnees.reinitialiserMotDePasse(emailCtrl.text, nouveauCtrl.text)) {
                  message = 'Mot de passe modifié. Vous pouvez vous connecter.';
                  Navigator.pop(contextDialogue);
                } else {
                  message = 'Aucun compte avec cet e-mail';
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(message)),
                );
              },
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.menthe,
      body: SafeArea(
        child: Center(
          // Largeur maximale : l'écran garde une forme de téléphone sur un ordinateur
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            // Permet de faire défiler l'écran si le clavier cache les champs
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LogoDtam(),
                    const SizedBox(height: 16),
                    const Text(
                      'Accédez et gérez vos opérations',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 30),

                    // ----- E-mail -----
                    const Text('E-MAIL', style: TextStyle(fontSize: 18, letterSpacing: 1)),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 24),

                    // ----- Mot de passe + lien de réinitialisation -----
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'MOT DE PASSE',
                          style: TextStyle(fontSize: 18, letterSpacing: 1),
                        ),
                        Flexible(
                          child: TextButton(
                            onPressed: _reinitialiserMotDePasse,
                            child: const Text(
                              'Réinitialiser le mot de passe',
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 15, color: Colors.black87),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _motDePasseController,
                      obscureText: _masquerMotDePasse,
                      decoration: InputDecoration(
                        hintText: 'Saisir votre mot de passe',
                        // L'œil : affiche ou masque le mot de passe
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
                    const SizedBox(height: 40),

                    // ----- Boutons -----
                    ElevatedButton(
                      onPressed: _seConnecter,
                      child: const Text('SE CONNECTER'),
                    ),
                    const SizedBox(height: 30),
                    const Center(
                      child: Text(
                        'Vous n\'avez pas de compte ?',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 10),
                                        ElevatedButton(
                      onPressed: _allerInscription,
                      child: const Text("S'INSCRIRE"),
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