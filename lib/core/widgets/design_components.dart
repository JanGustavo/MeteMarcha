// lib/core/widgets/design_components.dart
//
// Componentes base da identidade CARTADA. Única fonte de botão/card/tag/campo:
// telas não devem recriar essas peças com cor ou raio próprios — usam os tokens
// de lib/core/theme/app_theme.dart através destes componentes.

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum CartadaTagTone { accent, success, warning, info, neutral, error }

Color _toneColor(BuildContext context, CartadaTagTone tone) => switch (tone) {
      CartadaTagTone.accent => context.accent,
      CartadaTagTone.success => context.success,
      CartadaTagTone.warning => context.warning,
      CartadaTagTone.info => context.info,
      CartadaTagTone.error => context.error,
      CartadaTagTone.neutral => context.onSurface,
    };

/// Marca oficial CARTADA (losango, assets/nova_logo) rasterizada.
/// `height` é a altura da marca; sem altura, usa 24. A variante segue o tema:
/// vermelho vivo no escuro, vermelho profundo no claro; `onPrimary` força a
/// versão branco quente (para fundos vermelhos).
class CartadaBrandMark extends StatelessWidget {
  const CartadaBrandMark({super.key, this.height = 24, this.onPrimary = false});

  final double height;
  final bool onPrimary;

  @override
  Widget build(BuildContext context) {
    final asset = onPrimary
        ? 'assets/images/cartada_logo_claro.png'
        : context.isDark
            ? 'assets/images/cartada_logo_vivo.png'
            : 'assets/images/cartada_logo.png';
    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      gaplessPlayback: true,
    );
  }
}

/// O botão primário CARTADA: fundo vermelho profundo #A3231F com texto
/// branco quente (contraste 6.78). Estilo vem do tema, sem override local.
class CartadaPrimaryButton extends StatelessWidget {
  const CartadaPrimaryButton({
    super.key,
    required this.child,
    this.onPressed,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (icon != null) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: child,
      );
    }
    return ElevatedButton(onPressed: onPressed, child: child);
  }
}

/// O botão secundário CARTADA: contorno sobre a superfície do tema.
class CartadaSecondaryButton extends StatelessWidget {
  const CartadaSecondaryButton({
    super.key,
    required this.child,
    this.onPressed,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: child,
      );
    }
    return OutlinedButton(onPressed: onPressed, child: child);
  }
}

/// Card CARTADA: superfície do tema, raio único (lg) e borda do token.
class CartadaCard extends StatelessWidget {
  const CartadaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      margin: margin,
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      onTap: onTap,
      child: card,
    );
  }
}

/// A tag/chip única do app. Substitui badges e chips artesanais por tela.
class CartadaTag extends StatelessWidget {
  const CartadaTag({
    super.key,
    required this.label,
    this.icon,
    this.tone = CartadaTagTone.neutral,
    this.color,
  });

  final String label;
  final IconData? icon;
  final CartadaTagTone tone;

  /// Cor explícita (ex.: cor do treino). Se omitida, usa o tom do tema.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? _toneColor(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: c.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

/// Segmented control único do app (tema, altura mínima de 48dp, rótulos
/// curtos sem ícone para nunca truncar no meio da palavra).
class CartadaSegmented<T> extends StatelessWidget {
  const CartadaSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: [
        for (final (value, label) in segments)
          ButtonSegment<T>(value: value, label: Text(label)),
      ],
      selected: {selected},
      onSelectionChanged: (s) {
        if (s.isNotEmpty) onChanged(s.first);
      },
      showSelectedIcon: false,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, 48)),
        textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Empty state único: ícone discreto, uma frase, uma ação.
class CartadaEmptyState extends StatelessWidget {
  const CartadaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 36, color: context.onSurface),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        if (message != null) ...[
          const SizedBox(height: 6),
          Text(message!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.onSurface)),
        ],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ]),
    );
  }
}

/// Título de seção no padrão descritor (IBM Plex Mono, caixa alta).
class CartadaSectionHeader extends StatelessWidget {
  const CartadaSectionHeader(this.text, {super.key, this.bottom = 8});
  final String text;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, bottom),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text.toUpperCase(),
            style: AppTextStyles.descriptor(context.onSurface)),
      ),
    );
  }
}

/// Campo de texto CARTADA: decoração inteiramente do tema
/// (lib/core/theme/app_theme.dart → inputDecorationTheme).
class CartadaTextField extends StatelessWidget {
  const CartadaTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      maxLines: maxLines,
      style: TextStyle(color: context.onBackground, fontSize: 15),
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}
