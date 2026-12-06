import 'package:material_ui/material_ui.dart';

import '../models/vetement.dart';
import '../theme/app_theme.dart';
import '../utils/formatage.dart';
import 'design.dart';
import 'vetement_image.dart';

class VetementCard extends StatefulWidget {
  const VetementCard({super.key, required this.vetement, required this.onTap});

  final Vetement vetement;
  final VoidCallback onTap;

  @override
  State<VetementCard> createState() => _VetementCardState();
}

class _VetementCardState extends State<VetementCard> {
  bool _survol = false;

  @override
  Widget build(BuildContext context) {
    final vetement = widget.vetement;
    final arrondi = BorderRadius.circular(24);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _survol = true),
      onExit: (_) => setState(() => _survol = false),
      child: AnimatedScale(
        scale: _survol ? 1.04 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: arrondi,
            boxShadow: [
              BoxShadow(
                color: (_survol ? AppColors.rose : AppColors.violet)
                    .withValues(alpha: _survol ? 0.3 : 0.12),
                blurRadius: _survol ? 30 : 18,
                offset: Offset(0, _survol ? 16 : 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: arrondi,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(gradient: AppColors.degradeDoux),
                          ),
                          Hero(
                            tag: 'vetement-${vetement.id}',
                            child: AnimatedScale(
                              scale: _survol ? 1.08 : 1,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: VetementImage(
                                  source: vetement.imageUrl,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment(0, 0.3),
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0x00000000), Color(0x44000000)],
                                ),
                              ),
                            ),
                          ),
                          if (vetement.categorie.isNotEmpty)
                            Positioned(
                              top: 10,
                              left: 10,
                              child: _Badge(texte: vetement.categorie),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vetement.titre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppColors.encre,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Taille : ${vetement.taille}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          PastillePrix(texte: formaterPrix(vetement.prix)),
                        ],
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

class _Badge extends StatelessWidget {
  const _Badge({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          texte,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppColors.violet,
          ),
        ),
      ),
    );
  }
}
