import 'package:material_ui/material_ui.dart';

import '../models/article_panier.dart';
import '../services/auth_service.dart';
import '../services/panier_service.dart';
import '../services/profil_service.dart';
import '../services/vetement_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design.dart';
import 'catalogue_screen.dart';
import 'panier_screen.dart';
import 'profil_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.uid,
    required this.email,
    required this.authService,
    this.panierService,
    this.vetementService,
    this.profilService,
  });

  final String uid;
  final String email;
  final AuthService authService;
  final PanierService? panierService;
  final VetementService? vetementService;
  final ProfilService? profilService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _titres = [nomApplication, 'Mon panier', 'Mon profil'];

  late final PanierService _panierService = widget.panierService ?? PanierService();
  late final Stream<List<ArticlePanier>> _panier = _panierService.observer(widget.uid);

  int _ongletSelectionne = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarreDegrade(
        titre: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (enfant, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: enfant),
          ),
          child: Text(
            _titres[_ongletSelectionne],
            key: ValueKey(_ongletSelectionne),
          ),
        ),
      ),
      body: IndexedStack(
        index: _ongletSelectionne,
        children: [
          CatalogueScreen(uid: widget.uid, vetementService: widget.vetementService),
          PanierScreen(uid: widget.uid, panierService: _panierService),
          ProfilScreen(
            uid: widget.uid,
            email: widget.email,
            authService: widget.authService,
            profilService: widget.profilService,
          ),
        ],
      ),
      bottomNavigationBar: StreamBuilder<List<ArticlePanier>>(
        stream: _panier,
        builder: (context, snapshot) {
          final nombreArticles = snapshot.data?.length ?? 0;
          Widget panier(bool actif) => Badge(
                isLabelVisible: nombreArticles > 0,
                label: Text('$nombreArticles'),
                backgroundColor: AppColors.orange,
                textColor: Colors.white,
                child: Icon(
                  Icons.shopping_basket,
                  color: actif ? Colors.white : null,
                ),
              );

          return DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.violet.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: BottomNavigationBar(
                currentIndex: _ongletSelectionne,
                onTap: (index) => setState(() => _ongletSelectionne = index),
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                backgroundColor: Colors.white,
                selectedItemColor: AppColors.rose,
                unselectedItemColor: Colors.grey.shade500,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w900),
                items: [
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.attach_money),
                    activeIcon: _IconeActive(child: Icon(Icons.attach_money, color: Colors.white)),
                    label: 'Acheter',
                  ),
                  BottomNavigationBarItem(
                    icon: panier(false),
                    activeIcon: _IconeActive(child: panier(true)),
                    label: 'Panier',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.person),
                    activeIcon: _IconeActive(child: Icon(Icons.person, color: Colors.white)),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IconeActive extends StatelessWidget {
  const _IconeActive({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (context, echelle, enfant) => Transform.scale(scale: echelle, child: enfant),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
        decoration: BoxDecoration(
          gradient: AppColors.degrade,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.rose.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
