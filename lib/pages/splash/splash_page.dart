// lib/pages/splash/splash_page.dart
//
// Splash CARTADA: grafite sólido nos dois temas (identidade, exceção
// documentada à alternância de tema), sem glow, sem gradiente, sem shake.
// O botão usa o ElevatedButton do tema (vermelho profundo + texto quente).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../../core/theme/app_theme.dart';
import '../account/account_gate.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.graphite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Marca oficial CARTADA (assets/nova_logo) em branco quente.
                      Image.asset(
                        'assets/images/cartada_logo_claro.png',
                        height: 92,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 36),
                      Text.rich(
                        TextSpan(
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                fontSize: 52,
                                height: 0.95,
                                letterSpacing: -1.5,
                                color: AppColors.warmWhite,
                              ),
                          children: const [
                            TextSpan(
                              text: 'METE\n',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            TextSpan(
                              text: 'MARCHA',
                              style: TextStyle(
                                color: AppColors.primaryLight,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Treine. Registre. Evolua.',
                        style: AppTextStyles.descriptor(
                          AppColors.onSurface,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _motivationalItem(
                            Icons.bolt_rounded,
                            'Sem desculpas. Apenas resultados.',
                          ),
                          _motivationalItem(
                            Icons.fitness_center_rounded,
                            'Cargas, séries e intensidade máxima.',
                          ),
                          _motivationalItem(
                            Icons.trending_up_rounded,
                            'Consistência é a chave da evolução.',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (!kIsWeb) HapticFeedback.vibrate();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const AccountGate()),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'METE MARCHA!',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _motivationalItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryLight, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.onBackground,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
