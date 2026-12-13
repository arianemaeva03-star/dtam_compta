import 'package:flutter/material.dart';

/// Écran provisoire, affiché pour les modules qui ne sont pas encore codés.
/// Il sera remplacé par le vrai écran à chaque étape.
class EcranEnConstruction extends StatelessWidget {
  final String titre;

  const EcranEnConstruction(this.titre, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: const Center(
        child: Text('Écran en construction', style: TextStyle(fontSize: 20)),
      ),
    );
  }
}