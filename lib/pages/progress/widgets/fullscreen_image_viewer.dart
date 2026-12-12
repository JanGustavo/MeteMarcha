import 'dart:io';

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class FullscreenImageViewer extends StatelessWidget {
  final String imagePath;
  final String dateStr;

  const FullscreenImageViewer({
    super.key,
    required this.imagePath,
    required this.dateStr,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scrim,
      appBar: AppBar(
        backgroundColor: AppColors.scrim,
        iconTheme: const IconThemeData(color: AppColors.onPrimary),
        title: Text(
          'Foto de Progresso - $dateStr',
          style: const TextStyle(color: AppColors.onPrimary),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.file(
            File(imagePath),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image_rounded,
                    size: 64,
                    color: AppColors.onPrimary.withValues(alpha: 0.54),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Não foi possível carregar a imagem.',
                    style: TextStyle(color: AppColors.onPrimary.withValues(alpha: 0.7)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Plateau Detection & Warning ──────────────────────────────────────────────
