# DTAM Compta

Application de gestion comptable pour les petites entreprises et les commerces, développée avec Flutter.

Projet final – Développement d'applications – Diffo Tsafack Ariane Maeva

## Lancer l'application

1. Ouvrir le dossier du projet dans Visual Studio Code.
2. Dans le terminal, télécharger les packages :

   flutter pub get

3. Lancer l'application, au choix :

   flutter run -d chrome     (navigateur Chrome)
   flutter run -d edge       (navigateur Edge)
   flutter run -d windows    (application Windows)

Plateformes testées : Web (Edge) et Windows.

## Compte de démonstration

- Courriel : demo@dtam.ca
- Mot de passe : dtam1234

Des données d'exemple sont chargées au premier lancement. Elles peuvent être
remises à zéro dans le menu du compte → Mes données → Réinitialiser les données d'exemple.

## Organisation du code (dossier lib)

- models : les classes de données (produit, achat, vente, charge…)
- services : la gestion des données (sauvegarde JSON) et les calculs comptables
- outils : la TVH, le formatage et les validateurs
- theme : les couleurs du prototype Figma
- widgets : les composants réutilisables
- screens : les écrans de l'application
