import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/profil_utilisateur.dart';
import '../services/auth_service.dart';
import '../services/profil_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatage.dart';
import '../widgets/design.dart';
import 'ajouter_vetement_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({
    super.key,
    required this.uid,
    required this.email,
    required this.authService,
    this.profilService,
  });

  final String uid;
  final String email;
  final AuthService authService;
  final ProfilService? profilService;

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late final ProfilService _profilService = widget.profilService ?? ProfilService();

  final _motDePasseController = TextEditingController();
  final _anniversaireController = TextEditingController();
  final _adresseController = TextEditingController();
  final _codePostalController = TextEditingController();
  final _villeController = TextEditingController();

  bool _chargement = true;
  bool _sauvegardeEnCours = false;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  @override
  void dispose() {
    _motDePasseController.dispose();
    _anniversaireController.dispose();
    _adresseController.dispose();
    _codePostalController.dispose();
    _villeController.dispose();
    super.dispose();
  }

  Future<void> _chargerProfil() async {
    try {
      final profil = await _profilService.charger(widget.uid);
      _anniversaireController.text = profil.anniversaire;
      _adresseController.text = profil.adresse;
      _codePostalController.text = profil.codePostal;
      _villeController.text = profil.ville;
    } on FirebaseException catch (e) {
      debugPrint('Erreur de chargement du profil : ${e.code}');
      _afficherMessage('Impossible de charger votre profil.');
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  Future<void> _choisirAnniversaire() async {
    final maintenant = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: lireDate(_anniversaireController.text) ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: maintenant,
      helpText: 'Date de naissance',
    );
    if (date != null) {
      _anniversaireController.text = formaterDate(date);
    }
  }

  Future<void> _valider() async {
    setState(() => _sauvegardeEnCours = true);
    final profil = ProfilUtilisateur(
      anniversaire: _anniversaireController.text.trim(),
      adresse: _adresseController.text.trim(),
      codePostal: _codePostalController.text.trim(),
      ville: _villeController.text.trim(),
    );
    final nouveauMotDePasse = _motDePasseController.text;

    try {
      await _profilService.sauvegarder(widget.uid, profil);
      if (nouveauMotDePasse.isNotEmpty) {
        await widget.authService.changerMotDePasse(nouveauMotDePasse);
        _motDePasseController.clear();
      }
      _afficherMessage('Profil mis à jour avec succès !', couleur: AppColors.succes);
    } on FirebaseAuthException catch (e) {
      debugPrint('Erreur lors du changement de mot de passe : ${e.code}');
      _afficherMessage(AuthService.messageErreur(e.code));
    } on FirebaseException catch (e) {
      debugPrint('Erreur lors de la sauvegarde du profil : ${e.code}');
      _afficherMessage("Impossible d'enregistrer votre profil.");
    } finally {
      if (mounted) setState(() => _sauvegardeEnCours = false);
    }
  }

  Future<void> _seDeconnecter() async {
    Navigator.of(context).popUntil((route) => route.isFirst);
    await widget.authService.deconnecter();
  }

  void _ouvrirAjoutVetement() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AjouterVetementScreen()),
    );
  }

  void _afficherMessage(String message, {Color? couleur}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: couleur),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Apparition(child: _EnTeteProfil(email: widget.email)),
              const SizedBox(height: 20),
              Apparition(
                delai: 1,
                child: CarteBlanche(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          IconeDegrade(Icons.badge_outlined, taille: 36),
                          SizedBox(width: 12),
                          Flexible(
                            child: TexteDegrade(
                              'Mes informations',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        key: const Key('champLoginProfil'),
                        initialValue: widget.email,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Login',
                          prefixIcon: Icon(Icons.person_outline),
                          suffixIcon: Icon(Icons.lock, size: 18),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('champPasswordProfil'),
                        controller: _motDePasseController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          hintText: '••••••••',
                          helperText: 'Laissez vide pour conserver le mot de passe actuel',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('champAnniversaire'),
                        controller: _anniversaireController,
                        readOnly: true,
                        onTap: _choisirAnniversaire,
                        decoration: const InputDecoration(
                          labelText: 'Anniversaire',
                          hintText: 'JJ/MM/AAAA',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('champAdresse'),
                        controller: _adresseController,
                        decoration: const InputDecoration(
                          labelText: 'Adresse',
                          prefixIcon: Icon(Icons.home_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              key: const Key('champCodePostal'),
                              controller: _codePostalController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(5),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Code postal',
                                prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              key: const Key('champVille'),
                              controller: _villeController,
                              decoration: const InputDecoration(
                                labelText: 'Ville',
                                prefixIcon: Icon(Icons.location_city),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      BoutonDegrade(
                        libelle: 'Valider',
                        icone: Icons.check_rounded,
                        chargement: _sauvegardeEnCours,
                        onPressed: _valider,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Apparition(
                delai: 2,
                child: BoutonDegrade(
                  libelle: 'Ajouter un vêtement',
                  icone: Icons.add_a_photo_outlined,
                  degrade: AppColors.degradeChaud,
                  onPressed: _ouvrirAjoutVetement,
                ),
              ),
              const SizedBox(height: 12),
              Apparition(
                delai: 3,
                child: OutlinedButton.icon(
                  onPressed: _seDeconnecter,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger, width: 1.8),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnTeteProfil extends StatelessWidget {
  const _EnTeteProfil({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final initiale = email.isEmpty ? '?' : email[0].toUpperCase();

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.degrade,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.rose.withValues(alpha: 0.35),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (context, echelle, enfant) =>
                      Transform.scale(scale: echelle, child: enfant),
                  child: Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TexteDegrade(
                      initiale,
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bonjour !',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.workspace_premium, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Membre VIP',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
