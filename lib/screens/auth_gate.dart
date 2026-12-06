import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../widgets/design.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  AuthGate({super.key, AuthService? authService})
      : authService = authService ?? AuthService();

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authService.changements,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: FondDegrade(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Logo(taille: 96),
                    SizedBox(height: 28),
                    CircularProgressIndicator(color: Colors.white),
                  ],
                ),
              ),
            ),
          );
        }
        final utilisateur = snapshot.data;
        if (utilisateur == null) {
          return LoginScreen(authService: authService);
        }
        return HomeScreen(
          key: ValueKey(utilisateur.uid),
          uid: utilisateur.uid,
          email: utilisateur.email ?? '',
          authService: authService,
        );
      },
    );
  }
}
