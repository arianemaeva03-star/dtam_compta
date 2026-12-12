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
}