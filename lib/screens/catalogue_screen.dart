import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/vetement.dart';
import '../services/vetement_service.dart';
import '../theme/app_theme.dart';
import '../utils/filtrage.dart';
import '../widgets/design.dart';
import '../widgets/vetement_card.dart';
import 'detail_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key, required this.uid, this.vetementService});

  final String uid;
  final VetementService? vetementService;

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final Stream<List<Vetement>> _vetements =
      (widget.vetementService ?? VetementService()).observer();

  String? _categorie;
  String _recherche = '';

  void _ouvrirDetail(Vetement vetement) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DetailScreen(vetement: vetement, uid: widget.uid),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Vetement>>(
      stream: _vetements,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erreur de chargement des vêtements : ${snapshot.error}');
          return const MessageCentre(
            icone: Icons.cloud_off,
            texte: 'Impossible de charger les vêtements.',
            sousTitre: 'Vérifiez votre connexion puis réessayez.',
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final vetements = snapshot.data!;
        if (vetements.isEmpty) {
          return const MessageCentre(
            icone: Icons.checkroom,
            texte: 'Aucun vêtement disponible pour le moment.',
            sousTitre: 'Ajoutez le premier depuis votre profil.',
          );
        }
        final categories = categoriesDisponibles(vetements);
        final categorie = categories.contains(_categorie) ? _categorie : null;
        final resultats = filtrerVetements(
          vetements,
          categorie: categorie,
          recherche: _recherche,
        );

        return LayoutBuilder(
          builder: (context, contraintes) {
            final colonnes = max(2, contraintes.maxWidth ~/ 240);
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _EnTete(
                    nombreResultats: resultats.length,
                    categories: categories,
                    categorieSelectionnee: categorie,
                    onRecherche: (texte) => setState(() => _recherche = texte),
                    onCategorie: (valeur) => setState(() => _categorie = valeur),
                  ),
                ),
                if (resultats.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageCentre(
                      icone: Icons.search_off,
                      texte: 'Aucun vêtement ne correspond à votre recherche.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    sliver: SliverGrid.builder(
                      itemCount: resultats.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: colonnes,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.64,
                      ),
                      itemBuilder: (context, index) {
                        final vetement = resultats[index];
                        return Apparition(
                          key: ValueKey('${vetement.id}-$categorie'),
                          delai: index % 6,
                          decalage: 0.2,
                          child: VetementCard(
                            vetement: vetement,
                            onTap: () => _ouvrirDetail(vetement),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete({
    required this.nombreResultats,
    required this.categories,
    required this.categorieSelectionnee,
    required this.onRecherche,
    required this.onCategorie,
  });

  final int nombreResultats;
  final List<String> categories;
  final String? categorieSelectionnee;
  final ValueChanged<String> onRecherche;
  final ValueChanged<String?> onCategorie;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Apparition(child: _Banniere(nombreResultats: nombreResultats)),
          const SizedBox(height: 16),
          Apparition(
            delai: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.violet.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: TextField(
                key: const Key('champRecherche'),
                onChanged: onRecherche,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Rechercher un vêtement ou une marque',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: AppColors.rose, width: 2),
                  ),
                ),
              ),
            ),
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 14),
            Apparition(
              delai: 2,
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  children: [
                    _FiltreCategorie(
                      libelle: 'Tous',
                      selectionne: categorieSelectionnee == null,
                      onTap: () => onCategorie(null),
                    ),
                    for (final categorie in categories)
                      _FiltreCategorie(
                        libelle: categorie,
                        selectionne: categorie == categorieSelectionnee,
                        onTap: () => onCategorie(categorie),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Banniere extends StatelessWidget {
  const _Banniere({required this.nombreResultats});

  final int nombreResultats;

  @override
  Widget build(BuildContext context) {
    final pluriel = nombreResultats > 1 ? 's' : '';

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
            right: -20,
            top: -16,
            child: Transform.rotate(
              angle: -0.35,
              child: Icon(
                Icons.checkroom,
                size: 150,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            right: 90,
            bottom: -30,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Nouvelle collection',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Affirmez\nvotre style',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$nombreResultats article$pluriel disponible$pluriel',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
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

class _FiltreCategorie extends StatelessWidget {
  const _FiltreCategorie({
    required this.libelle,
    required this.selectionne,
    required this.onTap,
  });

  final String libelle;
  final bool selectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: AnimatedScale(
        scale: selectionne ? 1.06 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: ChoiceChip(
          label: Text(libelle),
          selected: selectionne,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          selectedColor: AppColors.rose,
          backgroundColor: Colors.white,
          elevation: selectionne ? 6 : 0,
          shadowColor: AppColors.rose.withValues(alpha: 0.5),
          shape: const StadiumBorder(),
          side: BorderSide(
            color: selectionne ? Colors.transparent : AppColors.lavande,
            width: 1.5,
          ),
          labelStyle: TextStyle(
            color: selectionne ? Colors.white : AppColors.encre,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
