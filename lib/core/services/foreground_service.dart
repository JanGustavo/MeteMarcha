import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Acoes rapidas da notificacao de treino ativo, repassadas ao isolate
/// principal (main.dart) via callback de dados da tarefa.
final foregroundActionController = StreamController<String>.broadcast();

const cartadaNotificationIcon = NotificationIcon(
  metaDataName: 'dev.jangustavo.metemarcha.service.CARTADA_ICON',
  backgroundColor: Color(0xFF17191C),
);

const workoutNotificationButtons = [
  NotificationButton(id: 'open', text: 'Abrir'),
  NotificationButton(id: 'pause_rest', text: 'Pausar descanso'),
  NotificationButton(id: 'finish', text: 'Finalizar'),
];

class ForegroundTaskService {
  static void init() {
    if (kIsWeb) return;
    try {
      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: 'active_workout_channel',
          channelName: 'Treino Ativo',
          channelDescription:
              'Mantém o treino ativo e o cronômetro funcionando em segundo plano',
          channelImportance: NotificationChannelImportance.LOW,
          priority: NotificationPriority.LOW,
          onlyAlertOnce: true,
        ),
        iosNotificationOptions: const IOSNotificationOptions(
          showNotification: true,
          playSound: false,
        ),
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.repeat(5000),
          autoRunOnBoot: false,
          allowWakeLock: true,
        ),
      );
    } catch (_) {}
  }

  static Future<void> start(String title, String body) async {
    if (kIsWeb) return;
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(
          notificationTitle: title,
          notificationText: body,
          notificationIcon: cartadaNotificationIcon,
          notificationButtons: workoutNotificationButtons,
        );
        return;
      }
      await FlutterForegroundTask.startService(
        notificationTitle: title,
        notificationText: body,
        notificationIcon: cartadaNotificationIcon,
        notificationButtons: workoutNotificationButtons,
        callback: startCallback,
      );
    } catch (_) {}
  }

  static Future<void> update(String title, String body) async {
    if (kIsWeb) return;
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(
          notificationTitle: title,
          notificationText: body,
          notificationIcon: cartadaNotificationIcon,
          notificationButtons: workoutNotificationButtons,
        );
      }
    } catch (_) {}
  }

  static Future<void> stop() async {
    if (kIsWeb) return;
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {}
  }
}

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(MyTaskHandler());
}

class MyTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    // O objetivo principal é manter o isolate do Flutter vivo.
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Sem tarefas recorrentes necessárias no background isolate.
  }

  @override
  void onNotificationButtonPressed(String id) {
    if (id == 'open') {
      FlutterForegroundTask.launchApp();
      return;
    }
    // 'pause_rest' e 'finish' sao tratados no isolate principal
    // (precisam do estado da tela de treino).
    try {
      FlutterForegroundTask.sendDataToMain({'type': 'fg_action', 'action': id});
    } catch (_) {}
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    // Cleanup opcional.
  }
}
