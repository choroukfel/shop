import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vetement.dart';
import '../services/classification_service.dart';
import '../services/vetement_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design.dart';

class AjouterVetementScreen extends StatefulWidget {
  const AjouterVetementScreen({
    super.key,
    this.vetementService,
    this.classificationService,
    this.imagePicker,
  });

  final VetementService? vetementService;
  final ClassificationService? classificationService;
  final ImagePicker? imagePicker;

  @override
  State<AjouterVetementScreen> createState() => _AjouterVetementScreenState();
}

class _AjouterVetementScreenState extends State<AjouterVetementScreen> {
  static const _tailleMaxImage = 700 * 1024;

  late final VetementService _vetementService = widget.vetementService ?? VetementService();
  late final ClassificationService _classificationService =
      widget.classificationService ?? ClassificationService();
  late final ImagePicker _picker = widget.imagePicker ?? ImagePicker();

  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _categorieController = TextEditingController();
  final _tailleController = TextEditingController();
  final _marqueController = TextEditingController();
  final _prixController = TextEditingController();

  Uint8List? _image;
  String _mimeType = 'image/jpeg';
  bool _analyseEnCours = false;
  bool _enregistrementEnCours = false;

  @override
  void dispose() {
    _titreController.dispose();
    _categorieController.dispose();
    _tailleController.dispose();
    _marqueController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  Future<void> _choisirImage(ImageSource source) async {
    try {
      final fichier = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (fichier == null) return;
      final octets = await fichier.readAsBytes();
      if (octets.lengthInBytes > _tailleMaxImage) {
        _afficherMessage('Image trop lourde : choisissez une image plus petite.');
        return;
      }
      setState(() {
        _image = octets;
        _mimeType = fichier.mimeType ?? _deduireMimeType(fichier.name);
        _categorieController.clear();
      });
      await _analyserImage();
    } on PlatformException catch (e) {
      debugPrint("Erreur lors de la sélection de l'image : ${e.code}");
      _afficherMessage("Impossible d'accéder aux images.");
    }
  }

  String _deduireMimeType(String nomFichier) {
    final extension = nomFichier.split('.').last.toLowerCase();
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> _analyserImage() async {
    final image = _image;
    if (image == null) return;
    setState(() => _analyseEnCours = true);
    try {
      final categorie = await _classificationService.classifier(image, _mimeType);
      debugPrint('Catégorie détectée par l\'IA : $categorie');
      _categorieController.text = categorie;
      if (categorie == 'Autre') {
        _afficherMessage("L'IA n'a pas reconnu de vêtement sur cette image.");
      }
    } catch (e) {
      debugPrint("Erreur lors de l'analyse IA : $e");
      _afficherMessage("La catégorie n'a pas pu être déterminée. Réessayez.");
    } finally {
      if (mounted) setState(() => _analyseEnCours = false);
    }
  }

  Future<void> _valider() async {
    final image = _image;
    if (image == null) {
      _afficherMessage('Veuillez choisir une image.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _enregistrementEnCours = true);
    final navigateur = Navigator.of(context);
    final messager = ScaffoldMessenger.of(context);
    final vetement = Vetement(
      titre: _titreController.text.trim(),
      categorie: _categorieController.text,
      taille: _tailleController.text.trim().toUpperCase(),
      marque: _marqueController.text.trim(),
      prix: double.parse(_prixController.text),
      imageUrl: 'data:$_mimeType;base64,${base64Encode(image)}',
    );

    try {
      await _vetementService.ajouter(vetement);
      messager.showSnackBar(
        SnackBar(
          content: Text('${vetement.titre} a été ajouté au catalogue.'),
          backgroundColor: AppColors.succes,
        ),
      );
      navigateur.pop();
    } on FirebaseException catch (e) {
      debugPrint("Erreur lors de l'ajout du vêtement : ${e.code}");
      _afficherMessage("Impossible d'enregistrer le vêtement.");
    } finally {
      if (mounted) setState(() => _enregistrementEnCours = false);
    }
  }

  void _afficherMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String? _champObligatoire(String? valeur) =>
      (valeur == null || valeur.trim().isEmpty) ? 'Champ obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    final cameraDisponible = _picker.supportsImageSource(ImageSource.camera);

    return Scaffold(
      appBar: const BarreDegrade(titre: Text('Ajouter un vêtement')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Apparition(
                    child: _ZoneImage(
                      image: _image,
                      analyseEnCours: _analyseEnCours,
                      onTap: () => _choisirImage(ImageSource.gallery),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Apparition(
                    delai: 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _choisirImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Galerie'),
                          ),
                        ),
                        if (cameraDisponible) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _choisirImage(ImageSource.camera),
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: const Text('Caméra'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Apparition(
                    delai: 2,
                    child: CarteBlanche(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const Key('champCategorie'),
                            controller: _categorieController,
                            readOnly: true,
                            canRequestFocus: false,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppColors.violet,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Catégorie (détectée par IA)',
                              hintText: "Choisissez d'abord une image",
                              fillColor: AppColors.lavande.withValues(alpha: 0.5),
                              prefixIcon: const Icon(Icons.auto_awesome, color: AppColors.rose),
                              suffixIcon: _analyseEnCours
                                  ? const Padding(
                                      padding: EdgeInsets.all(14),
                                      child: SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      ),
                                    )
                                  : _image != null
                                      ? IconButton(
                                          tooltip: "Relancer l'analyse",
                                          icon: const Icon(Icons.refresh),
                                          onPressed: _analyserImage,
                                        )
                                      : null,
                            ),
                            validator: (valeur) => (valeur == null || valeur.isEmpty)
                                ? "La catégorie n'a pas encore été déterminée"
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _titreController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Titre',
                              prefixIcon: Icon(Icons.title),
                            ),
                            validator: _champObligatoire,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _tailleController,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Taille',
                                    hintText: 'S, M, L, 42...',
                                    prefixIcon: Icon(Icons.straighten),
                                  ),
                                  validator: _champObligatoire,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  key: const Key('champPrix'),
                                  controller: _prixController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  decoration: const InputDecoration(
                                    labelText: 'Prix',
                                    suffixText: 'DH',
                                    prefixIcon: Icon(Icons.payments_outlined),
                                  ),
                                  validator: (valeur) {
                                    final prix = int.tryParse(valeur ?? '');
                                    if (prix == null || prix <= 0) return 'Prix invalide';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _marqueController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Marque',
                              prefixIcon: Icon(Icons.sell_outlined),
                            ),
                            validator: _champObligatoire,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Apparition(
                    delai: 3,
                    child: BoutonDegrade(
                      libelle: 'Valider',
                      icone: Icons.check_rounded,
                      chargement: _enregistrementEnCours,
                      onPressed: _analyseEnCours ? null : _valider,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoneImage extends StatelessWidget {
  const _ZoneImage({
    required this.image,
    required this.analyseEnCours,
    required this.onTap,
  });

  final Uint8List? image;
  final bool analyseEnCours;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.degrade,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.rose.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 260,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: image == null
                    ? Column(
                        key: const ValueKey('vide'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const IconeDegrade(Icons.add_photo_alternate_outlined, taille: 76),
                          const SizedBox(height: 14),
                          const Text(
                            'Touchez pour choisir une photo',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppColors.encre,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.auto_awesome, size: 16, color: AppColors.rose),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    "L'IA détectera la catégorie automatiquement",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        key: ValueKey(image.hashCode),
                        fit: StackFit.expand,
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(gradient: AppColors.degradeDoux),
                          ),
                          Image.memory(image!, fit: BoxFit.contain),
                          if (analyseEnCours)
                            const Positioned(
                              left: 0,
                              right: 0,
                              bottom: 16,
                              child: Center(child: _PastilleAnalyse()),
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

class _PastilleAnalyse extends StatelessWidget {
  const _PastilleAnalyse();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.degrade,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.rose.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 10),
            Text(
              "L'IA analyse votre photo...",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
