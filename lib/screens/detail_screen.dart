import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vetement.dart';
import '../services/panier_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatage.dart';
import '../widgets/design.dart';
import '../widgets/vetement_image.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.vetement,
    required this.uid,
    this.panierService,
  });

  final Vetement vetement;
  final String uid;
  final PanierService? panierService;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final PanierService _panierService = widget.panierService ?? PanierService();

  bool _ajoutEnCours = false;
  bool _ajoute = false;

  Future<void> _ajouterAuPanier() async {
    setState(() => _ajoutEnCours = true);
    final messager = ScaffoldMessenger.of(context);
    try {
      await _panierService.ajouter(widget.uid, widget.vetement);
      if (mounted) setState(() => _ajoute = true);
      messager.showSnackBar(
        SnackBar(
          content: Text('${widget.vetement.titre} a été ajouté au panier.'),
          backgroundColor: AppColors.succes,
        ),
      );
    } on FirebaseException catch (e) {
      debugPrint("Erreur lors de l'ajout au panier : ${e.code}");
      messager.showSnackBar(
        const SnackBar(content: Text("Impossible d'ajouter ce vêtement au panier.")),
      );
    } finally {
      if (mounted) setState(() => _ajoutEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vetement = widget.vetement;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.violet,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
              title: Text(
                vetement.titre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.degradeDoux),
                  ),
                  Hero(
                    tag: 'vetement-${vetement.id}',
                    child: VetementImage(
                      source: vetement.imageUrl,
                      fit: BoxFit.contain,
                      tailleIcone: 96,
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0, 0.2),
                        end: Alignment.bottomCenter,
                        colors: [Color(0x006A11CB), Color(0xCC6A11CB)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Apparition(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                vetement.titre,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.encre,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            PastillePrix(texte: formaterPrix(vetement.prix), grand: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Apparition(
                        delai: 1,
                        child: Row(
                          children: [
                            Expanded(
                              child: _TuileInfo(
                                icone: Icons.category_outlined,
                                libelle: 'Catégorie',
                                valeur: vetement.categorie,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _TuileInfo(
                                icone: Icons.straighten,
                                libelle: 'Taille',
                                valeur: vetement.taille,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _TuileInfo(
                                icone: Icons.sell_outlined,
                                libelle: 'Marque',
                                valeur: vetement.marque,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (vetement.description.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Apparition(
                          delai: 2,
                          child: CarteBlanche(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const TexteDegrade(
                                  'Description',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 8),
                                Text(vetement.description, style: const TextStyle(height: 1.4)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Retour'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: BoutonDegrade(
                    libelle: 'Ajouter au panier',
                    icone: _ajoute ? Icons.check_circle : Icons.add_shopping_cart,
                    chargement: _ajoutEnCours,
                    onPressed: _ajouterAuPanier,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TuileInfo extends StatelessWidget {
  const _TuileInfo({
    required this.icone,
    required this.libelle,
    required this.valeur,
  });

  final IconData icone;
  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return CarteBlanche(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      child: Column(
        children: [
          IconeDegrade(icone, taille: 42),
          const SizedBox(height: 10),
          Text(libelle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            valeur.isEmpty ? '-' : valeur,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: AppColors.encre,
            ),
          ),
        ],
      ),
    );
  }
}
