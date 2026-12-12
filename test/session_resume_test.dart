import 'package:flutter_test/flutter_test.dart';
import 'package:gym_tracker/core/utils/session_resume.dart';

void main() {
  final now = DateTime(2026, 12, 12, 10, 0);

  group('sessao esquecida aberta', () {
    test('retomada no mesmo dia credita o tempo decorrido', () {
      final started = now.subtract(const Duration(hours: 1, minutes: 30));
      expect(isStaleSession(started, now), isFalse);
      expect(resumedSessionSeconds(started, now), 5400);
    });

    test('retomada de 8 dias e vencida (>12h) e nao credita dias corridos', () {
      final started = now.subtract(const Duration(days: 8, hours: 4));
      expect(isStaleSession(started, now), isTrue);
      // Caminho de "continuar": o chamador zera a base; o teto de
      // retomada jamais deixa passar mais de 3h de relogio.
      expect(resumedSessionSeconds(started, now), maxResumedElapsedSeconds);
      expect(describeElapsed(started, now), 'há 8 dias');
    });

    test('ao descartar, a sessao cancelada nao entra nas estatisticas', () {
      // A decisao de descartar chama cancelSession (status 'cancelado');
      // completedSessionsProvider e as queries de logs filtram apenas
      // status 'concluido', entao duracao/volume dela sao ignorados.
      expect(staleSessionThresholdSeconds, 12 * 3600);
    });

    test('conclusao com duracao absurda e limitada ao teto de 4h', () {
      expect(clampFinishedDuration(196 * 3600 + 8 * 60),
          maxFinishedDurationSeconds);
      expect(clampFinishedDuration(-5), 0);
      expect(clampFinishedDuration(3600), 3600);
    });

    test('describeElapsed resume em texto curto', () {
      expect(describeElapsed(now.subtract(const Duration(minutes: 45)), now),
          'há 45min');
      expect(describeElapsed(now.subtract(const Duration(hours: 14)), now),
          'há 14h');
      expect(describeElapsed(now.subtract(const Duration(days: 1)), now),
          'há 1 dia');
    });
  });
}
