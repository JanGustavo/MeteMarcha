import 'core/services/squad_invite_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'core/theme/app_theme.dart';
import 'core/providers/providers.dart';
import 'core/services/notification_service.dart';
import 'core/services/foreground_service.dart';
import 'core/services/deep_link_service.dart';
import 'core/media/photo_capture.dart';
import 'core/widgets/global_rest_timer_overlay.dart';
import 'pages/splash/splash_page.dart';
import 'core/widgets/overlay_control_panel.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
late final ProviderContainer globalProviderContainer;

@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    // Painel flutuante roda sobre outros apps: grafite CARTADA fixo.
    theme: AppTheme.dark,
    home: const OverlayControlPanel(),
  ));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  await StoryPhotoCaptureRecovery.restoreLostPhoto();
  globalProviderContainer = ProviderContainer();

  // Inicializa o serviço de notificações, o foreground service e os links de widgets
  await NotificationService().init();
  ForegroundTaskService.init();
  // Acoes rapidas da notificacao de treino ativo -> acoes na tela de treino.
  FlutterForegroundTask.addTaskDataCallback((data) {
    if (data is Map && data['type'] == 'fg_action') {
      foregroundActionController.add(data['action'].toString());
    }
  });
  DeepLinkService.init();
  await SquadInviteService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final ProviderContainer? container;
  const MyApp({super.key, this.container});

  @override
  Widget build(BuildContext context) {
    ProviderContainer activeContainer;
    try {
      activeContainer = container ?? globalProviderContainer;
    } catch (_) {
      activeContainer = ProviderContainer();
    }

    return UncontrolledProviderScope(
      container: activeContainer,
      child: Consumer(
        builder: (context, ref, child) {
          final themeMode = ref.watch(themeModeProvider);
          return MaterialApp(
            title: 'Mete Marcha',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            navigatorKey: navigatorKey,
            home: const SplashPage(),
            builder: (context, child) {
              return Stack(
                children: [
                  if (child != null) child,
                  const GlobalRestTimerOverlay(),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
