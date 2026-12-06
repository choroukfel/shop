import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/profil_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design.dart';

class RegisterScreen extends StatefulWidget {
  RegisterScreen({
    super.key,
    required this.authService,
    ProfilService? profilService,
  }) : profilService = profilService ?? ProfilService();

  final AuthService authService;
  final ProfilService profilService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _motDePasseController = TextEditingController();
  final _confirmationController = TextEditingController();

  bool _inscriptionEnCours = false;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _motDePasseController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _sInscrire() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _inscriptionEnCours = true);
    final messager = ScaffoldMessenger.of(context);
    final navigateur = Navigator.of(context);
    final nom = _nomController.text.trim();
    final email = _emailController.text.trim();

    try {
      final utilisateur = await widget.authService.inscrire(
        email: email,
        motDePasse: _motDePasseController.text,
        nom: nom,
      );
      if (utilisateur != null) {
        await widget.profilService.creer(uid: utilisateur.uid, nom: nom, email: email);
      }
      messager.showSnackBar(
        const SnackBar(
          content: Text('Compte créé avec succès !'),
          backgroundColor: AppColors.succes,
        ),
      );
      navigateur.pop();
    } on FirebaseAuthException catch (e) {
      debugPrint('Échec de l\'inscription : ${e.code}');
      messager.showSnackBar(SnackBar(content: Text(AuthService.messageErreur(e.code))));
    } on FirebaseException catch (e) {
      debugPrint('Erreur Firestore à l\'inscription : ${e.code}');
      messager.showSnackBar(
        const SnackBar(content: Text('Compte créé, mais le profil n\'a pas pu être enregistré.')),
      );
    } finally {
      if (mounted) setState(() => _inscriptionEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Créer un compte'),
        backgroundColor: Colors.transparent,
      ),
      body: FondDegrade(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Apparition(
                  decalage: 0.08,
                  child: CarteBlanche(
                    opacite: 0.96,
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: IconeDegrade(Icons.person_add_alt_1, taille: 64)),
                          const SizedBox(height: 12),
                          TexteDegrade(
                            'Rejoignez-nous',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _nomController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nom complet',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: (valeur) => (valeur == null || valeur.trim().isEmpty)
                                ? 'Veuillez saisir votre nom'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Login (e-mail)',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (valeur) {
                              final texte = valeur?.trim() ?? '';
                              if (texte.isEmpty) return 'Veuillez saisir votre e-mail';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texte)) {
                                return 'Adresse e-mail invalide';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _motDePasseController,
                            obscureText: true,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: (valeur) => (valeur == null || valeur.length < 6)
                                ? '6 caractères minimum'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _confirmationController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Confirmer le password',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: (valeur) => valeur != _motDePasseController.text
                                ? 'Les mots de passe ne correspondent pas'
                                : null,
                          ),
                          const SizedBox(height: 24),
                          BoutonDegrade(
                            libelle: 'Créer mon compte',
                            icone: Icons.auto_awesome,
                            chargement: _inscriptionEnCours,
                            onPressed: _sInscrire,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
