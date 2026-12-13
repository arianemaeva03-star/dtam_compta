import 'package:flutter/material.dart';

import 'services/calculs.dart';
import 'theme/app_theme.dart';
import 'outils/format.dart';

void main() {
  runApp(const DtamCompta());
}

class DtamCompta extends StatelessWidget {
  const DtamCompta({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DTAM Compta',
      debugShowCheckedModeBanner: false, // enlève la bande "DEBUG"
      theme: AppTheme.theme, // applique les couleurs du Figma partout
      home: const EcranTest(),
    );
  }
}

/// Écran provisoire pour vérifier le thème et les calculs.
/// Il sera remplacé par l'écran de connexion à l'étape 4.
class EcranTest extends StatelessWidget {
  const EcranTest({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DTAM Compta')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Résultat net : ${formatMontant(Calculs.resultatNet())}',
                style: const TextStyle(fontSize: 24)),
            Text('TVH à remettre : ${formatMontant(Calculs.tvhARemettre())}'),
            const SizedBox(height: 20),
            const TextField(
              decoration: InputDecoration(hintText: 'Saisir votre adresse e-mail'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              child: const Text('SE CONNECTER'),
            ),
          ],
        ),
      ),
    );
  }
}