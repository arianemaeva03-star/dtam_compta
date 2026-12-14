import 'package:flutter/material.dart';

import 'screens/connexion.dart';
import 'services/donnees.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser shared_preferences au démarrage
  WidgetsFlutterBinding.ensureInitialized();
  // On récupère les données sauvegardées avant d'afficher l'application
  await donnees.charger();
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
