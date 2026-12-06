import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _motDePasseController = TextEditingController();

  bool _motDePasseVisible = false;
  bool _connexionEnCours = false;
  String? _erreur;

  @override
  void dispose() {
    _loginController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    final login = _loginController.text.trim();
    final motDePasse = _motDePasseController.text;

    if (login.isEmpty || motDePasse.isEmpty) {
      debugPrint('Connexion impossible : login ou mot de passe vide.');
      setState(() => _erreur = 'Veuillez saisir votre login et votre mot de passe.');
      return;
    }

    setState(() {
      _connexionEnCours = true;
      _erreur = null;
    });

    try {
      await widget.authService.connecter(login: login, motDePasse: motDePasse);
      debugPrint('Connexion réussie pour $login.');
    } on FirebaseAuthException catch (e) {
      debugPrint("Échec de connexion pour $login : l'utilisateur n'existe pas ou le mot de passe est faux (${e.code}).");
      if (mounted) setState(() => _erreur = AuthService.messageErreur(e.code));
    } catch (e) {
      debugPrint('Erreur inattendue lors de la connexion : $e');
      if (mounted) setState(() => _erreur = 'Une erreur inattendue est survenue.');
    } finally {
      if (mounted) setState(() => _connexionEnCours = false);
    }
  }

  void _ouvrirInscription() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RegisterScreen(authService: widget.authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(nomApplication),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: Logo(taille: 64)),
                        const SizedBox(height: 12),
                        TexteDegrade(
                          'Bienvenue',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Connectez-vous pour découvrir la collection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          key: const Key('champLogin'),
                          controller: _loginController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Login',
                            hintText: 'exemple@email.com',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const Key('champPassword'),
                          controller: _motDePasseController,
                          obscureText: !_motDePasseVisible,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _seConnecter(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _motDePasseVisible ? 'Masquer' : 'Afficher',
                              icon: Icon(
                                _motDePasseVisible ? Icons.visibility_off : Icons.visibility,
                              ),
                              onPressed: () =>
                                  setState(() => _motDePasseVisible = !_motDePasseVisible),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          child: _erreur == null
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(top: 14),
                                  child: _MessageErreur(texte: _erreur!),
                                ),
                        ),
                        const SizedBox(height: 20),
                        BoutonDegrade(
                          libelle: 'Se connecter',
                          icone: Icons.arrow_forward_rounded,
                          chargement: _connexionEnCours,
                          onPressed: _seConnecter,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Pas encore de compte ?'),
                            TextButton(
                              onPressed: _ouvrirInscription,
                              child: const Text("S'inscrire"),
                            ),
                          ],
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
    );
  }
}

class _MessageErreur extends StatelessWidget {
  const _MessageErreur({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texte,
              style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
