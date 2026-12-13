import 'package:flutter/material.dart';

import 'screens/connexion.dart';
import 'theme/app_theme.dart';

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
      home: const EcranConnexion(), // premier écran de l'application
    );
  }
}