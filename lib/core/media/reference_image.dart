import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';

Future<String?> pickReferenceImage() async {
  final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 768,
      maxHeight: 768,
      imageQuality: 75);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > 256 * 1024)
    throw Exception('Escolha uma imagem menor que 256 KB.');
  return base64Encode(bytes);
}

class ReferenceImage extends StatelessWidget {
  const ReferenceImage({super.key, required this.encoded, this.height = 180});
  final String encoded;
  final double height;

  Widget _placeholder(BuildContext context) => Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: context.divider),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 28, color: context.onSurface),
            const SizedBox(height: 6),
            Text('Imagem indisponível',
                style: TextStyle(fontSize: 12, color: context.onSurface)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    try {
      return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Image.memory(base64Decode(encoded),
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(context)));
    } catch (_) {
      return _placeholder(context);
    }
  }
}
