import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/article_panier.dart';
import '../services/panier_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatage.dart';
import '../widgets/design.dart';
import '../widgets/vetement_image.dart';

class PanierScreen extends StatefulWidget {
  const PanierScreen({super.key, required this.uid, this.panierService});

  final String uid;
  final PanierService? panierService;

  @override
  State<PanierScreen> createState() => _PanierScreenState();
}

class _PanierScreenState extends State<PanierScreen> {
  late final PanierService _panierService =
      widget.panierService ?? PanierService();
  late final Stream<List<ArticlePanier>> _articles = _panierService.observer(
    widget.uid,
  );

  Future<void> _retirer(ArticlePanier article) async {
    final messager = ScaffoldMessenger.of(context);
    try {
      await _panierService.retirer(widget.uid, article.id);
    } on FirebaseException catch (e) {
      debugPrint('Erreur lors du retrait du panier : ${e.code}');
      messager.showSnackBar(
        const SnackBar(content: Text('Impossible de retirer cet article.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ArticlePanier>>(
      stream: _articles,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erreur de chargement du panier : ${snapshot.error}');
          return const MessageCentre(
            icone: Icons.cloud_off,
            texte: 'Impossible de charger le panier.',
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final articles = snapshot.data!;
        if (articles.isEmpty) {
          return const MessageCentre(
            icone: Icons.shopping_basket_outlined,
            texte: 'Votre panier est vide.',
            sousTitre: "Craquez pour une pièce depuis l'onglet Acheter !",
          );
        }
        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: articles.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final article = articles[index];
                  return Apparition(
                    key: ValueKey(article.id),
                    delai: index % 6,
                    child: _LigneArticle(
                      article: article,
                      onRetirer: () => _retirer(article),
                    ),
                  );
                },
              ),
            ),
            _BarreTotal(
              total: PanierService.calculerTotal(articles),
              nombreArticles: articles.length,
            ),
          ],
        );
      },
    );
  }
}

class _LigneArticle extends StatelessWidget {
  const _LigneArticle({required this.article, required this.onRetirer});

  final ArticlePanier article;
  final VoidCallback onRetirer;

  @override
  Widget build(BuildContext context) {
    return CarteBlanche(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 84,
              height: 96,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: AppColors.degradeDoux,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: VetementImage(
                    source: article.imageUrl,
                    fit: BoxFit.contain,
                    tailleIcone: 32,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.titre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.encre,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Taille : ${article.taille}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  PastillePrix(texte: formaterPrix(article.prix)),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Retirer du panier',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.danger.withValues(alpha: 0.1),
            ),
            icon: const Icon(Icons.close, color: AppColors.danger),
            onPressed: onRetirer,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _BarreTotal extends StatelessWidget {
  const _BarreTotal({required this.total, required this.nombreArticles});

  final double total;
  final int nombreArticles;

  @override
  Widget build(BuildContext context) {
    final pluriel = nombreArticles > 1 ? 's' : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
      decoration: BoxDecoration(
        gradient: AppColors.degrade,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.rose.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$nombreArticles article$pluriel',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (enfant, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutBack,
                  ),
                  child: enfant,
                ),
                child: Text(
                  formaterPrix(total),
                  key: ValueKey(total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
