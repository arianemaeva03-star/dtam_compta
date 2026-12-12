/// Un produit du stock de l'entreprise (ex. : riz, huile, savon).
class Produit {
  final int id;
  String nom;
  double prixAchat; // prix payé au fournisseur (par unité, avant taxes)
  double prixVente; // prix demandé au client (par unité, avant taxes)
  int stockInitial; // quantité au moment où on crée le produit
  DateTime? dateExpiration; // null = le produit n'expire pas

  Produit({
    required this.id,
    required this.nom,
    required this.prixAchat,
    required this.prixVente,
    required this.stockInitial,
    this.dateExpiration,
  });

  /// Nombre de jours avant l'expiration (négatif si déjà expiré).
  int? joursAvantExpiration() {
    if (dateExpiration == null) return null;
    final maintenant = DateTime.now();
    final aujourdhui = DateTime(maintenant.year, maintenant.month, maintenant.day);
    return dateExpiration!.difference(aujourdhui).inDays;
  }

  /// Le produit est déjà expiré : il doit être mis de côté.
  bool get estExpire {
    final jours = joursAvantExpiration();
    return jours != null && jours < 0;
  }

  /// Le produit expire dans 30 jours ou moins.
  bool get expireBientot {
    final jours = joursAvantExpiration();
    return jours != null && jours >= 0 && jours <= 30;
  }
}