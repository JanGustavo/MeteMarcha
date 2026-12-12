// lib/core/utils/session_resume.dart
//
// Regras de retomada de sessao esquecida aberta.
// Sem tracking de tempo ativo no modelo, a duracao retomada usa tetos:
// - suspensao > 12h: sessao vencida, o usuario decide continuar ou descartar
// - retomada <= 12h: conta no maximo 3h de relogio (teto de retomada)
// - conclusao: qualquer duracao e limitada a 4h no finishSession
// Assim, dias corridos nunca viram duracao de treino (ex.: 196h).

const int staleSessionThresholdSeconds = 12 * 3600;
const int maxResumedElapsedSeconds = 3 * 3600;
const int maxFinishedDurationSeconds = 4 * 3600;

bool isStaleSession(DateTime startedAt, DateTime now) =>
    now.difference(startedAt).inSeconds > staleSessionThresholdSeconds;

/// Segundos a creditar ao retomar uma sessao nao vencida (com teto).
int resumedSessionSeconds(DateTime startedAt, DateTime now) {
  final elapsed = now.difference(startedAt).inSeconds;
  if (elapsed <= 0) return 0;
  return elapsed > maxResumedElapsedSeconds
      ? maxResumedElapsedSeconds
      : elapsed;
}

/// Teto defensivo aplicado na conclusao, independente do chamador.
int clampFinishedDuration(int seconds) {
  if (seconds < 0) return 0;
  return seconds > maxFinishedDurationSeconds
      ? maxFinishedDurationSeconds
      : seconds;
}

/// Texto curto do tempo decorrido para o dialogo de retomada
/// (ex.: "há 3 dias", "há 14h", "há 45min").
String describeElapsed(DateTime startedAt, DateTime now) {
  final diff = now.difference(startedAt);
  if (diff.isNegative || diff.inMinutes < 1) return 'agora há pouco';
  if (diff.inHours < 1) return 'há ${diff.inMinutes}min';
  if (diff.inHours < 24) return 'há ${diff.inHours}h';
  final days = diff.inDays;
  return days == 1 ? 'há 1 dia' : 'há $days dias';
}
