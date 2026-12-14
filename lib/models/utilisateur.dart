/// Un utilisateur de l'application (créé à l'inscription).
class Utilisateur {
  String nomComplet;
  String email;
  String motDePasse;
  String nomEntreprise;
  String telephone;

  Utilisateur({
    required this.nomComplet,
    required this.email,
    required this.motDePasse,
    this.nomEntreprise = '',
    this.telephone = '',
  });

  /// Transforme l'objet en Map, pour le sauvegarder en JSON
  Map<String, dynamic> toJson() => {
        'nomComplet': nomComplet,
        'email': email,
        'motDePasse': motDePasse,
        'nomEntreprise': nomEntreprise,
        'telephone': telephone,
      };

  /// Recrée l'objet à partir du JSON sauvegardé
  factory Utilisateur.fromJson(Map<String, dynamic> json) => Utilisateur(
        nomComplet: json['nomComplet'],
        email: json['email'],
        motDePasse: json['motDePasse'],
        nomEntreprise: json['nomEntreprise'] ?? '',
        telephone: json['telephone'] ?? '',
      );
}