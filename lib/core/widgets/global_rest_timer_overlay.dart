// lib/core/widgets/global_rest_timer_overlay.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/rest_timer_provider.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';

class GlobalRestTimerOverlay extends ConsumerWidget {
  const GlobalRestTimerOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(restTimerProvider);

    // Só exibe se o descanso estiver ativo e o usuário NÃO estiver na página do treino
    if (!timerState.isActive || timerState.inWorkoutPage) {
      return const SizedBox.shrink();
    }

    final minutes = timerState.remainingSeconds ~/ 60;
    final seconds = timerState.remainingSeconds % 60;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final progress = timerState.totalSeconds > 0
        ? timerState.remainingSeconds / timerState.totalSeconds
        : 0.0;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () => NotificationService.openActiveWorkout(),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.graphite.withValues(
                      alpha: 0.92), // Vermelho escuro semi-transparente
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.primary, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.timer_rounded,
                              color: AppColors.primaryLight,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'DESCANSO EM ANDAMENTO',
                                    style: TextStyle(
                                      color: AppColors.primaryLight,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    timerState.dayName ?? 'Treino',
                                    style: const TextStyle(
                                      color: AppColors.onPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              timeStr,
                              style: const TextStyle(
                                color: AppColors.onPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                fontFamily: AppTextStyles.monoFamily,
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              icon: Icon(Icons.close_rounded,
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.7),
                                  size: 18),
                              onPressed: () {
                                ref
                                    .read(restTimerProvider.notifier)
                                    .cancelRest();
                              },
                              // Alvo minimo CARTADA: 48dp.
                              constraints: const BoxConstraints(
                                  minWidth: 48, minHeight: 48),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor:
                            AppColors.onPrimary.withValues(alpha: 0.10),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryLight),
                        minHeight: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
