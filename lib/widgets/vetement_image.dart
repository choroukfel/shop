import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class VetementImage extends StatelessWidget {
  const VetementImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.tailleIcone = 48,
  });

  final String source;
  final BoxFit fit;
  final double tailleIcone;

  static Uint8List? decoderDataUri(String dataUri) {
    final separateur = dataUri.indexOf(',');
    if (!dataUri.startsWith('data:image') || separateur < 0) return null;
    try {
      return base64Decode(dataUri.substring(separateur + 1));
    } on FormatException {
      return null;
    }
  }

  Widget _remplacement() {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.degradeDoux),
      child: Center(
        child: Icon(
          Icons.checkroom,
          size: tailleIcone,
          color: AppColors.violet.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return _remplacement();

    if (source.startsWith('data:')) {
      final octets = decoderDataUri(source);
      if (octets == null) return _remplacement();
      return Image.memory(
        octets,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _remplacement(),
      );
    }

    return Image.network(
      source,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _remplacement(),
      loadingBuilder: (context, child, progression) {
        if (progression == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
    );
  }
}
