import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/achat.dart';
import '../models/charge.dart';
import '../models/element_bilan.dart';
import '../models/produit.dart';
import '../models/utilisateur.dart';
import '../models/vente.dart';

/// Gère toutes les données de l'application.
/// Les données sont gardées en mémoire dans des listes (comme vu en cours),
/// et sauvegardées en JSON sur l'appareil après chaque changement
/// (avec le package shared_preferences) : elles restent quand on ferme l'application.
class DataService {
  // Le nom sous lequel les données sont enregistrées sur l'appareil
  static const _cle = 'dtam_compta_donnees';

  final List<Utilisateur> utilisateurs = [];
  Utilisateur? utilisateurConnecte;

  final List<Produit> produits = [];
  final List<Achat> achats = [];
  final List<Vente> ventes = [];
  final List<Charge> charges = [];
  final List<ElementBilan> elementsBilan = [];

  // Chaque nouvel élément reçoit un numéro (id) unique
  int _dernierId = 0;
  int nouvelId() {
    _dernierId++;
    return _dernierId;
  }

  // ===================== SAUVEGARDE (JSON) =====================

  /// Charge les données sauvegardées, au démarrage de l'application.
  /// Au tout premier lancement, il n'y a rien : on met les données d'exemple.
  Future<void> charger() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString(_cle);

    if (texte == null) {
      _chargerExemples();
      await sauvegarder();
      return;
    }

    try {
      final json = jsonDecode(texte) as Map<String, dynamic>;
      _dernierId = json['dernierId'];
      utilisateurs.addAll((json['utilisateurs'] as List).map((e) => Utilisateur.fromJson(e)));
      produits.addAll((json['produits'] as List).map((e) => Produit.fromJson(e)));
      achats.addAll((json['achats'] as List).map((e) => Achat.fromJson(e)));
      ventes.addAll((json['ventes'] as List).map((e) => Vente.fromJson(e)));
      charges.addAll((json['charges'] as List).map((e) => Charge.fromJson(e)));
      elementsBilan.addAll((json['elementsBilan'] as List).map((e) => ElementBilan.fromJson(e)));
    } catch (erreur) {
      // Si la sauvegarde est abîmée, on repart des données d'exemple
      await reinitialiser();
    }
  }

  /// Enregistre toutes les listes en JSON sur l'appareil
  Future<void> sauvegarder() async {
    final prefs = await SharedPreferences.getInstance();
    final json = {
      'dernierId': _dernierId,
      'utilisateurs': utilisateurs.map((u) => u.toJson()).toList(),
      'produits': produits.map((p) => p.toJson()).toList(),
      'achats': achats.map((a) => a.toJson()).toList(),
      'ventes': ventes.map((v) => v.toJson()).toList(),
      'charges': charges.map((c) => c.toJson()).toList(),
      'elementsBilan': elementsBilan.map((e) => e.toJson()).toList(),
    };
    await prefs.setString(_cle, jsonEncode(json));
  }

  /// Efface tout et remet les données d'exemple (utile pour une démonstration)
  Future<void> reinitialiser() async {
    utilisateurs.clear();
    produits.clear();
    achats.clear();
    ventes.clear();
    charges.clear();
    elementsBilan.clear();
    utilisateurConnecte = null;
    _dernierId = 0;
    _chargerExemples();
    await sauvegarder();
  }

  // ===================== UTILISATEURS =====================

  /// Retourne false si l'email est déjà utilisé.
  bool inscrire(String nomComplet, String email, String motDePasse) {
    final emailMinuscule = email.trim().toLowerCase();
    final existe = utilisateurs.any((u) => u.email == emailMinuscule);
    if (existe) return false;

    utilisateurs.add(Utilisateur(
      nomComplet: nomComplet,
      email: emailMinuscule,
      motDePasse: motDePasse,
    ));
    sauvegarder();
    return true;
  }

  /// Retourne true si l'email et le mot de passe sont corrects.
  bool connecter(String email, String motDePasse) {
    final emailMinuscule = email.trim().toLowerCase();
    for (final u in utilisateurs) {
      if (u.email == emailMinuscule && u.motDePasse == motDePasse) {
        utilisateurConnecte = u;
        return true;
      }
    }
    return false;
  }

  void deconnecter() {
    utilisateurConnecte = null;
  }

  /// Change le mot de passe d'un compte. Retourne false si l'email n'existe pas.
  bool reinitialiserMotDePasse(String email, String nouveauMotDePasse) {
    final emailMinuscule = email.trim().toLowerCase();
    for (final u in utilisateurs) {
      if (u.email == emailMinuscule) {
        u.motDePasse = nouveauMotDePasse;
        sauvegarder();
        return true;
      }
    }
    return false;
  }

  // ===================== PRODUITS (STOCK) =====================

  Produit? trouverProduit(int id) {
    for (final p in produits) {
      if (p.id == id) return p;
    }
    return null;
  }

  void ajouterProduit(Produit produit) {
    produits.add(produit);
    sauvegarder();
  }

  void modifierProduit(Produit produit) {
    final index = produits.indexWhere((p) => p.id == produit.id);
    if (index != -1) produits[index] = produit;
    sauvegarder();
  }

  /// Retourne false si le produit est utilisé dans un achat ou une vente
  /// (on ne peut pas le supprimer sans fausser les calculs).
  bool supprimerProduit(int id) {
    final utilise = achats.any((a) => a.produitId == id) ||
        ventes.any((v) => v.produitId == id);
    if (utilise) return false;

    produits.removeWhere((p) => p.id == id);
    sauvegarder();
    return true;
  }

  int quantiteAchetee(int produitId) {
    int total = 0;
    for (final a in achats) {
      if (a.produitId == produitId) total += a.quantite;
    }
    return total;
  }

  int quantiteVendue(int produitId) {
    int total = 0;
    for (final v in ventes) {
      if (v.produitId == produitId) total += v.quantite;
    }
    return total;
  }

  /// Stock final = stock initial + quantités achetées - quantités vendues
  int stockFinal(Produit produit) {
    return produit.stockInitial +
        quantiteAchetee(produit.id) -
        quantiteVendue(produit.id);
  }

  // ===================== ACHATS =====================

  void ajouterAchat(Achat achat) {
    achats.add(achat);
    sauvegarder();
  }

  void modifierAchat(Achat achat) {
    final index = achats.indexWhere((a) => a.id == achat.id);
    if (index != -1) achats[index] = achat;
    sauvegarder();
  }

  void supprimerAchat(int id) {
    achats.removeWhere((a) => a.id == id);
    sauvegarder();
  }

  // ===================== VENTES =====================

  void ajouterVente(Vente vente) {
    ventes.add(vente);
    sauvegarder();
  }

  void modifierVente(Vente vente) {
    final index = ventes.indexWhere((v) => v.id == vente.id);
    if (index != -1) ventes[index] = vente;
    sauvegarder();
  }

  void supprimerVente(int id) {
    ventes.removeWhere((v) => v.id == id);
    sauvegarder();
  }

  // ===================== CHARGES =====================

  void ajouterCharge(Charge charge) {
    charges.add(charge);
    sauvegarder();
  }

  void modifierCharge(Charge charge) {
    final index = charges.indexWhere((c) => c.id == charge.id);
    if (index != -1) charges[index] = charge;
    sauvegarder();
  }

  void supprimerCharge(int id) {
    charges.removeWhere((c) => c.id == id);
    sauvegarder();
  }

  // ===================== BILAN =====================

  void ajouterElementBilan(ElementBilan element) {
    elementsBilan.add(element);
    sauvegarder();
  }

  void modifierElementBilan(ElementBilan element) {
    final index = elementsBilan.indexWhere((e) => e.id == element.id);
    if (index != -1) elementsBilan[index] = element;
    sauvegarder();
  }

  void supprimerElementBilan(int id) {
    elementsBilan.removeWhere((e) => e.id == id);
    sauvegarder();
  }

  // ===================== DONNÉES D'EXEMPLE =====================

  /// Quelques données pour que l'application ne soit pas vide
  /// lors de la démonstration (ce mois-ci et le mois dernier).
  void _chargerExemples() {
    final maintenant = DateTime.now();
    final ceMois = DateTime(maintenant.year, maintenant.month, 1);
    final moisDernier = DateTime(maintenant.year, maintenant.month - 1, 10);

    // Compte de démonstration
    utilisateurs.add(Utilisateur(
      nomComplet: 'Utilisateur Démo',
      email: 'demo@dtam.ca',
      motDePasse: 'dtam1234',
      nomEntreprise: 'Épicerie DTAM',
      telephone: '416 555-0123',
    ));

    // Produits
    final riz = Produit(
      id: nouvelId(),
      nom: 'Riz 25 kg',
      prixAchat: 32,
      prixVente: 55,
      stockInitial: 30,
      dateExpiration: maintenant.add(const Duration(days: 300)),
    );
    final huile = Produit(
      id: nouvelId(),
      nom: 'Huile 5 L',
      prixAchat: 18,
      prixVente: 30,
      stockInitial: 30,
      dateExpiration: maintenant.add(const Duration(days: 20)), // expire bientôt
    );
    final lait = Produit(
      id: nouvelId(),
      nom: 'Lait 1 L',
      prixAchat: 1.5,
      prixVente: 2.5,
      stockInitial: 40,
      dateExpiration: maintenant.subtract(const Duration(days: 3)), // expiré
    );
    final savon = Produit(
      id: nouvelId(),
      nom: 'Savon (paquet)',
      prixAchat: 1,
      prixVente: 2,
      stockInitial: 100,
    ); // pas de date d'expiration
    produits.addAll([riz, huile, lait, savon]);

    // Achats
    achats.addAll([
      Achat(id: nouvelId(), produitId: riz.id, fournisseur: 'Grossiste Ali', quantite: 20, prixUnitaire: 32, date: moisDernier),
      Achat(id: nouvelId(), produitId: huile.id, fournisseur: 'Distribution Nord', quantite: 15, prixUnitaire: 18, date: ceMois),
      Achat(id: nouvelId(), produitId: savon.id, fournisseur: 'Grossiste Ali', quantite: 50, prixUnitaire: 1, date: ceMois),
    ]);

    // Ventes
    ventes.addAll([
      Vente(id: nouvelId(), produitId: riz.id, client: 'Restaurant Le Baobab', quantite: 30, prixUnitaire: 55, date: moisDernier),
      Vente(id: nouvelId(), produitId: huile.id, client: 'Client comptoir', quantite: 20, prixUnitaire: 30, date: moisDernier),
      Vente(id: nouvelId(), produitId: riz.id, client: 'Client comptoir', quantite: 15, prixUnitaire: 55, date: ceMois),
      Vente(id: nouvelId(), produitId: savon.id, client: 'Client comptoir', quantite: 40, prixUnitaire: 2, date: ceMois),
      Vente(id: nouvelId(), produitId: huile.id, client: 'Restaurant Le Baobab', quantite: 8, prixUnitaire: 30, date: ceMois),
    ]);

    // Charges
    charges.addAll([
      Charge(id: nouvelId(), libelle: 'Loyer du local', categorie: 'Loyer', montant: 300, taxable: true, date: moisDernier),
      Charge(id: nouvelId(), libelle: 'Livraison', categorie: 'Transport', montant: 60, taxable: true, date: moisDernier),
      Charge(id: nouvelId(), libelle: 'Loyer du local', categorie: 'Loyer', montant: 300, taxable: true, date: ceMois),
      Charge(id: nouvelId(), libelle: 'Facture Hydro', categorie: 'Électricité', montant: 80, taxable: true, date: ceMois),
    ]);

    // Bilan
    elementsBilan.addAll([
      ElementBilan(id: nouvelId(), nom: 'Argent en banque', type: TypeBilan.actif, montant: 8500),
      ElementBilan(id: nouvelId(), nom: 'Réfrigérateur', type: TypeBilan.actif, montant: 2200),
      ElementBilan(id: nouvelId(), nom: 'Emprunt bancaire', type: TypeBilan.passif, montant: 5000),
    ]);
  }
}

/// L'instance unique utilisée par tous les écrans de l'application.
final DataService donnees = DataService();