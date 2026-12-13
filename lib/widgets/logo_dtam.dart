import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Logo et nom de l'application, affichés en haut des écrans (comme dans le Figma).
/// C'est un widget réutilisable : on l'écrit une fois et on l'utilise partout.
class LogoDtam extends StatelessWidget {
  const LogoDtam({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Carré blanc avec le logo rond
        Container(
          width: 100,
          height: 100,
          color: Colors.white,
          padding: const EdgeInsets.all(6),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.marine, width: 2),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calculate_outlined, color: AppColors.marine, size: 26),
                Text(
                  'DTAM',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.marine,
                  ),
                ),
                Text('Compta', style: TextStyle(fontSize: 11, color: AppColors.marine)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Nom de l'application à droite du logo
        const Expanded(
          child: Text('DTAM Compta', style: TextStyle(fontSize: 30)),
        ),
      ],
    );
  }
}