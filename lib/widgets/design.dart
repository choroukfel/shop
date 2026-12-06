import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class FondDegrade extends StatelessWidget {
  const FondDegrade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.degrade),
      child: Stack(
        children: [
          const Positioned(top: -90, right: -70, child: _Bulle(taille: 280, opacite: 0.16)),
          const Positioned(bottom: -120, left: -80, child: _Bulle(taille: 340, opacite: 0.13)),
          const Positioned(top: 200, left: -50, child: _Bulle(taille: 130, opacite: 0.10)),
          const Positioned(bottom: 160, right: 30, child: _Bulle(taille: 60, opacite: 0.18)),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Bulle extends StatelessWidget {
  const _Bulle({required this.taille, required this.opacite});

  final double taille;
  final double opacite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacite),
      ),
    );
  }
}

class Apparition extends StatefulWidget {
  const Apparition({
    super.key,
    required this.child,
    this.delai = 0,
    this.decalage = 0.12,
  });

  final Widget child;
  final int delai;
  final double decalage;

  @override
  State<Apparition> createState() => _ApparitionState();
}

class _ApparitionState extends State<Apparition> with SingleTickerProviderStateMixin {
  static const _dureeBase = 480;
  static const _pas = 80;

  late final AnimationController _controleur;
  late final Animation<double> _courbe;
  late final Animation<Offset> _glissement;

  @override
  void initState() {
    super.initState();
    final retard = _pas * widget.delai.clamp(0, 8);
    final total = _dureeBase + retard;
    _controleur = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _courbe = CurvedAnimation(
      parent: _controleur,
      curve: Interval(retard / total, 1, curve: Curves.easeOutCubic),
    );
    _glissement = Tween(
      begin: Offset(0, widget.decalage),
      end: Offset.zero,
    ).animate(_courbe);
    _controleur.forward();
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _courbe,
      child: SlideTransition(position: _glissement, child: widget.child),
    );
  }
}

class BoutonDegrade extends StatefulWidget {
  const BoutonDegrade({
    super.key,
    required this.libelle,
    required this.onPressed,
    this.icone,
    this.chargement = false,
    this.degrade = AppColors.degrade,
  });

  final String libelle;
  final VoidCallback? onPressed;
  final IconData? icone;
  final bool chargement;
  final Gradient degrade;

  @override
  State<BoutonDegrade> createState() => _BoutonDegradeState();
}

class _BoutonDegradeState extends State<BoutonDegrade> {
  bool _appuye = false;

  @override
  Widget build(BuildContext context) {
    final actif = widget.onPressed != null && !widget.chargement;
    final arrondi = BorderRadius.circular(30);

    return AnimatedScale(
      scale: _appuye ? 0.95 : 1,
      duration: const Duration(milliseconds: 120),
      child: AnimatedOpacity(
        opacity: actif || widget.chargement ? 1 : 0.55,
        duration: const Duration(milliseconds: 200),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: widget.degrade,
            borderRadius: arrondi,
            boxShadow: [
              BoxShadow(
                color: AppColors.rose.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: arrondi,
              onTap: actif ? widget.onPressed : null,
              onHighlightChanged: (valeur) => setState(() => _appuye = valeur),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (enfant, animation) =>
                          ScaleTransition(scale: animation, child: enfant),
                      child: widget.chargement
                          ? const SizedBox(
                              key: ValueKey('chargement'),
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : widget.icone == null
                              ? const SizedBox.shrink()
                              : Icon(
                                  widget.icone,
                                  key: ValueKey(widget.icone),
                                  color: Colors.white,
                                ),
                    ),
                    if (widget.chargement || widget.icone != null) const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.libelle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TexteDegrade extends StatelessWidget {
  const TexteDegrade(this.texte, {super.key, this.style, this.textAlign});

  final String texte;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (zone) => AppColors.degrade.createShader(Offset.zero & zone.size),
      child: Text(texte, style: style, textAlign: textAlign),
    );
  }
}

class IconeDegrade extends StatelessWidget {
  const IconeDegrade(this.icone, {super.key, this.taille = 44, this.degrade = AppColors.degrade});

  final IconData icone;
  final double taille;
  final Gradient degrade;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        gradient: degrade,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.rose.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icone, color: Colors.white, size: taille * 0.5),
    );
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.taille = 72});

  final double taille;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (context, echelle, enfant) => Transform.scale(scale: echelle, child: enfant),
      child: Container(
        width: taille,
        height: taille,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.violet.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.degrade),
          child: Icon(Icons.shopping_bag, color: Colors.white, size: taille * 0.45),
        ),
      ),
    );
  }
}

class CarteBlanche extends StatelessWidget {
  const CarteBlanche({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.opacite = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double opacite;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacite),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class BarreDegrade extends StatelessWidget implements PreferredSizeWidget {
  const BarreDegrade({super.key, required this.titre, this.actions});

  final Widget titre;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: titre,
      actions: actions,
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.degrade),
        child: SizedBox.expand(),
      ),
    );
  }
}

class PastillePrix extends StatelessWidget {
  const PastillePrix({super.key, required this.texte, this.grand = false});

  final String texte;
  final bool grand;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.degrade,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: grand ? 16 : 10, vertical: grand ? 8 : 4),
        child: Text(
          texte,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: grand ? 20 : 14,
          ),
        ),
      ),
    );
  }
}

class MessageCentre extends StatelessWidget {
  const MessageCentre({super.key, required this.icone, required this.texte, this.sousTitre});

  final IconData icone;
  final String texte;
  final String? sousTitre;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Apparition(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconeDegrade(icone, taille: 96),
              const SizedBox(height: 20),
              Text(
                texte,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.encre,
                ),
              ),
              if (sousTitre != null) ...[
                const SizedBox(height: 6),
                Text(
                  sousTitre!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
