// lib/core/widgets/overlay_control_panel.dart

import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../../core/theme/app_theme.dart';

class OverlayControlPanel extends StatefulWidget {
  const OverlayControlPanel({super.key});

  @override
  State<OverlayControlPanel> createState() => _OverlayControlPanelState();
}

class _OverlayControlPanelState extends State<OverlayControlPanel> {
  // Estado local sincronizado do treino
  String exerciseName = "Carregando...";
  double weight = 0.0;
  int reps = 10;
  int currentSerie = 1;
  int exerciseIndex = 0;
  List<String> exercises = [];
  List<bool> exercisesCompleted = [];

  // Rest Timer
  int timerSeconds = 0;
  int timerMax = 0;
  bool isResting = false;

  // Estado da Janela Flutuante
  bool isExpanded = false;
  bool showExerciseList = false;

  ReceivePort? _overlayPort;

  @override
  void initState() {
    super.initState();

    // Escuta atualizações de estado vindas do app principal via channel
    FlutterOverlayWindow.overlayListener.listen((event) {
      _processStateUpdate(event);
    });

    // Também escuta via IsolatePort para contornar suspensão do platform channel
    _overlayPort = ReceivePort();
    IsolateNameServer.removePortNameMapping('workout_overlay_port');
    IsolateNameServer.registerPortWithName(
        _overlayPort!.sendPort, 'workout_overlay_port');
    _overlayPort!.listen((event) {
      debugPrint(
          '[OverlayControlPanel] Recebeu estado via IsolatePort: $event');
      _processStateUpdate(event);
    });
  }

  @override
  void dispose() {
    IsolateNameServer.removePortNameMapping('workout_overlay_port');
    _overlayPort?.close();
    super.dispose();
  }

  void _processStateUpdate(dynamic event) {
    if (event == null) return;
    try {
      final Map<String, dynamic> msg = event is Map
          ? Map<String, dynamic>.from(event)
          : Map<String, dynamic>.from(jsonDecode(event.toString()));

      if (msg['type'] == 'state_update') {
        setState(() {
          exerciseName = msg['exerciseName'] ?? 'Exercício';
          weight = (msg['weight'] as num?)?.toDouble() ?? 0.0;
          reps = msg['reps'] as int? ?? 10;
          exerciseIndex = msg['exerciseIndex'] as int? ?? 0;
          exercises = List<String>.from(msg['exercises'] ?? []);
          exercisesCompleted = List<bool>.from(msg['exercisesCompleted'] ?? []);
          currentSerie = msg['currentSerie'] as int? ?? 1;
          timerSeconds = msg['timerSeconds'] as int? ?? 0;
          timerMax = msg['timerMax'] as int? ?? 0;
          isResting = msg['isResting'] as bool? ?? false;
        });
      }
    } catch (e) {
      debugPrint('Erro no overlay ao processar estado: $e');
    }
  }

  void _sendAction(String type, [Map<String, dynamic>? extra]) {
    final Map<String, dynamic> msg = {'type': type};
    if (extra != null) {
      msg.addAll(extra);
    }

    // Tenta enviar via IsolateNameServer
    final sendPort = IsolateNameServer.lookupPortByName('workout_main_port');
    if (sendPort != null) {
      debugPrint('[OverlayControlPanel] Enviando acao via IsolatePort: $type');
      sendPort.send(msg);
    } else {
      debugPrint(
          '[OverlayControlPanel] IsolatePort nao encontrado, enviando via shareData: $type');
    }

    // Sempre envia via shareData para manter compatibilidade e redundância
    FlutterOverlayWindow.shareData(msg);
  }

  Future<void> _minimize() async {
    setState(() {
      isExpanded = false;
      showExerciseList = false;
    });
    final double pixelRatio = MediaQuery.of(context).devicePixelRatio;
    await FlutterOverlayWindow.resizeOverlay(
      (76 * pixelRatio).round(),
      (76 * pixelRatio).round(),
      true,
    );
  }

  Future<void> _maximize() async {
    setState(() {
      isExpanded = true;
    });
    final double pixelRatio = MediaQuery.of(context).devicePixelRatio;
    await FlutterOverlayWindow.resizeOverlay(
      (330 * pixelRatio).round(),
      (390 * pixelRatio).round(),
      true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: !isExpanded ? _buildMinimizedBubble() : _buildExpandedPanel(),
    );
  }

  Widget _buildMinimizedBubble() {
    return GestureDetector(
      onTap: _maximize,
      child: Center(
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.scrim.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
            border: Border.all(
              color: AppColors.onPrimary.withValues(alpha: 0.8),
              width: 2.0,
            ),
          ),
          child: Center(
            child: isResting
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '⏳',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        '${timerSeconds}s',
                        style: const TextStyle(
                          color: AppColors.onPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                : const Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.onPrimary,
                    size: 32,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedPanel() {
    return Center(
      child: Container(
        width: 320,
        height: 380,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.scrim.withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(
                  color: AppColors.onPrimary.withValues(alpha: 0.1),
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  // Cabeçalho (Title Bar)
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onPanUpdate: (details) async {
                      try {
                        final position =
                            await FlutterOverlayWindow.getOverlayPosition();
                        final double newX = position.x + details.delta.dx;
                        final double newY = position.y + details.delta.dy;
                        await FlutterOverlayWindow.moveOverlay(
                            OverlayPosition(newX, newY));
                      } catch (e) {
                        debugPrint('Erro ao mover overlay: $e');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(Icons.music_note_rounded,
                                      size: 14, color: AppColors.onPrimary),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'TREINO EM PROGRESSO',
                                style: TextStyle(
                                  color: AppColors.onPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: _minimize,
                                icon: Icon(Icons.remove,
                                    color: context.onSurface, size: 18),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: () async {
                                  try {
                                    await FlutterOverlayWindow.closeOverlay();
                                  } catch (e) {
                                    debugPrint('Erro ao fechar overlay: $e');
                                  }
                                },
                                icon: const Icon(Icons.close,
                                    color: AppColors.primaryLight, size: 18),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Caixa do Exercício com seletor
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showExerciseList = !showExerciseList;
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.onPrimary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(
                          color: AppColors.onPrimary.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exerciseName,
                                  style: const TextStyle(
                                    color: AppColors.onPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Série Atual: $currentSerie',
                                  style: TextStyle(
                                    color: AppColors.onPrimary
                                        .withValues(alpha: 0.5),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            showExerciseList
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (showExerciseList)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(
                            color: AppColors.onPrimary.withValues(alpha: 0.1),
                          ),
                        ),
                        child: exercises.isEmpty
                            ? Center(
                                child: Text(
                                  'Nenhum exercício carregado.',
                                  style: TextStyle(color: context.onSurface),
                                ),
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                itemCount: exercises.length,
                                itemBuilder: (context, index) {
                                  final isCurrent = index == exerciseIndex;
                                  final isCompleted =
                                      index < exercisesCompleted.length &&
                                          exercisesCompleted[index];
                                  return ListTile(
                                    dense: true,
                                    title: Text(
                                      exercises[index],
                                      style: TextStyle(
                                        color: isCurrent
                                            ? AppColors.primary
                                            : AppColors.onPrimary
                                                .withValues(alpha: 0.8),
                                        fontWeight: isCurrent
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    trailing: isCompleted
                                        ? const Icon(Icons.check_circle,
                                            color: AppColors.success, size: 16)
                                        : null,
                                    onTap: () {
                                      _sendAction(
                                          'select_exercise', {'index': index});
                                      setState(() {
                                        showExerciseList = false;
                                      });
                                    },
                                  );
                                },
                              ),
                      ),
                    )
                  else ...[
                    // Área de Carga e Repetição
                    Expanded(
                      child: Row(
                        children: [
                          // Carga (Peso)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.onPrimary.withValues(alpha: 0.02),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.lg),
                                border: Border.all(
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.02),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Peso (kg)',
                                    style: TextStyle(
                                        color: context.onSurface, fontSize: 11),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (weight >= 0.5) weight -= 0.5;
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.onPrimary
                                                .withValues(alpha: 0.08),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.remove,
                                              color: AppColors.onPrimary,
                                              size: 14),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${weight.toStringAsFixed(1)} kg',
                                        style: const TextStyle(
                                          color: AppColors.onPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            weight += 0.5;
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.onPrimary
                                                .withValues(alpha: 0.08),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.add,
                                              color: AppColors.onPrimary,
                                              size: 14),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Repetições
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.onPrimary.withValues(alpha: 0.02),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.lg),
                                border: Border.all(
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.02),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Repetições',
                                    style: TextStyle(
                                        color: context.onSurface, fontSize: 11),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (reps > 1) reps--;
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.onPrimary
                                                .withValues(alpha: 0.08),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.remove,
                                              color: AppColors.onPrimary,
                                              size: 14),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '$reps',
                                        style: const TextStyle(
                                          color: AppColors.onPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            reps++;
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.onPrimary
                                                .withValues(alpha: 0.08),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.add,
                                              color: AppColors.onPrimary,
                                              size: 14),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Rest Timer status bar se ativo
                    if (isResting)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              '⏳ Descanso: ',
                              style: TextStyle(
                                  color: AppColors.success,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${timerSeconds}s restantes',
                              style: const TextStyle(
                                  color: AppColors.onPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                _sendAction('stop_rest_timer');
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(
                                  Icons.close,
                                  color: AppColors.primaryLight,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Botões de Ação
                    Row(
                      children: [
                        // Salvar Série
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              debugPrint(
                                  '[OverlayControlPanel] Clique em SALVAR SÉRIE - peso: $weight, reps: $reps');
                              _sendAction('save_series',
                                  {'peso': weight, 'reps': reps});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.check,
                                color: AppColors.onPrimary, size: 16),
                            label: const Text(
                              'SALVAR SÉRIE',
                              style: TextStyle(
                                color: AppColors.onPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Próximo
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              debugPrint(
                                  '[OverlayControlPanel] Clique em PRÓXIMO');
                              _sendAction('next_exercise');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.arrow_forward,
                                color: AppColors.onPrimary, size: 16),
                            label: const Text(
                              'PRÓXIMO',
                              style: TextStyle(
                                color: AppColors.onPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Clique para abrir o app completo
                  GestureDetector(
                    onTap: () {
                      _sendAction('open_app');
                    },
                    child: Text(
                      'Clique para abrir o app completo',
                      style: TextStyle(
                        color: AppColors.onPrimary.withValues(alpha: 0.4),
                        fontSize: 10,
                        decoration: TextDecoration.underline,
                      ),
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
