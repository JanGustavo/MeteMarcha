// lib/core/database/app_database.dart
//
// IMPORTANTE: após qualquer alteração neste arquivo rode:
//   dart run build_runner build --delete-conflicting-outputs
//
// O arquivo app_database.g.dart é gerado automaticamente.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../media/exercise_catalog.dart';
import 'database_helper.dart'
    if (dart.library.js_interop) 'database_helper_web.dart';
import '../utils/session_resume.dart';

export 'package:drift/drift.dart' hide Column, Table;

part 'app_database.g.dart';

// ═══════════════════════════════════════════════════════════════════
// TABLES
// ═══════════════════════════════════════════════════════════════════

/// Exercício base — template reutilizável entre divisões.
/// O peso e as repetições ficam no ExerciseLog para preservar histórico.
@DataClassName('Exercise')
class Exercises extends Table {
  TextColumn get trainingMode =>
      text().withDefault(const Constant('musculacao'))();
  TextColumn get measurementType =>
      text().withDefault(const Constant('reps'))();
  TextColumn get referenceImage => text().nullable()();
  IntColumn get id => integer().autoIncrement()();

  TextColumn get nome => text()();

  /// Peito | Costas | Ombro | Tríceps | Bíceps | Quadríceps | Posterior | Panturrilha | Core | Glúteo
  TextColumn get grupoMuscular => text()();

  /// Link YouTube/referência para ver a execução
  TextColumn get link => text().nullable()();

  /// Se true: cada lado é trabalhado separadamente.
  /// Impacta o cálculo de volume: peso × reps × 2 quando lado = 'ambos'.
  BoolColumn get isUnilateral => boolean().withDefault(const Constant(false))();

  /// Livre | Barra | Haltere | Cabo | Máquina | Peso Corporal | Smith
  TextColumn get equipamento => text().withDefault(const Constant('Livre'))();

  /// Tempo de descanso padrão em segundos (padrão 90s)
  IntColumn get tempoDescansoSegundos =>
      integer().withDefault(const Constant(90))();

  /// Volume recomendado (ex: "3x12")
  TextColumn get volume => text().nullable()();

  /// Incrementado a cada sessão concluída (não a cada série).
  IntColumn get vezesFeito => integer().withDefault(const Constant(0))();

  /// Observações / Dicas de biomecânica para o exercício
  TextColumn get observacoes => text().nullable()();
}

/// Divisão de treino: ABC / ABCD / ABCDE / Custom
@DataClassName('WorkoutSplit')
class WorkoutSplits extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// ABC | ABCD | ABCDE | CUSTOM
  TextColumn get tipo => text()();

  /// Nome exibido ao usuário
  TextColumn get nome => text()();

  /// Apenas uma divisão pode estar ativa por vez
  BoolColumn get ativo => boolean().withDefault(const Constant(false))();
}

/// Dia dentro de uma divisão: A, B, C…
@DataClassName('WorkoutDay')
class WorkoutDays extends Table {
  TextColumn get coverImage => text().nullable()();
  IntColumn get id => integer().autoIncrement()();

  IntColumn get splitId => integer().references(WorkoutSplits, #id)();

  /// A, B, C, D, E
  TextColumn get letra => text()();

  /// "Peito e Tríceps", "Costas e Bíceps", etc.
  TextColumn get nome => text()();
}

/// Relação dia ↔ exercício com ordenação manual
@DataClassName('WorkoutDayExercise')
class WorkoutDayExercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get dayId => integer().references(WorkoutDays, #id)();

  IntColumn get exerciseId => integer().references(Exercises, #id)();

  /// 0-based; controla a ordem de exibição no treino
  IntColumn get ordem => integer()();
}

/// Uma sessão de treino executada (começa ao clicar no dia, termina ao concluir)
@DataClassName('WorkoutSession')
class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get dayId => integer().nullable().references(WorkoutDays, #id)();

  /// ISO 8601 — "2025-06-07T08:30:00.000"
  TextColumn get data => text()();

  /// em_andamento | concluido | cancelado
  TextColumn get status => text().withDefault(const Constant('em_andamento'))();

  /// Duração total em segundos; preenchido ao concluir
  IntColumn get duracaoSegundos => integer().nullable()();
}

/// Log de uma série de um exercício dentro de uma sessão.
///
/// Exercício unilateral gera:
///   - 1 log com lado='ambos' (simplificado), OU
///   - 2 logs com lado='esquerdo' e 'direito' (granular).
/// O usuário escolhe no momento da execução.
@DataClassName('ExerciseLog')
class ExerciseLogs extends Table {
  TextColumn get trainingMetrics => text().nullable()();
  IntColumn get id => integer().autoIncrement()();

  IntColumn get exerciseId => integer().references(Exercises, #id)();

  IntColumn get sessionId => integer().references(WorkoutSessions, #id)();

  TextColumn get data => text()();

  /// kg — pode ser 0 para exercícios de peso corporal
  RealColumn get peso => real()();

  IntColumn get repeticoes => integer()();

  /// O número da série (1, 2, 3...)
  IntColumn get serie => integer().withDefault(const Constant(1))();

  /// ambos | esquerdo | direito
  /// Para bilaterais, sempre 'ambos'.
  TextColumn get lado => text().withDefault(const Constant('ambos'))();

  /// false = série pulada/não realizada (mantém no histórico como ausência)
  BoolColumn get concluido => boolean().withDefault(const Constant(true))();

  /// O equipamento utilizado na execução (pode sobrescrever a recomendação do exercício)
  TextColumn get equipamento => text().nullable()();

  /// Observações adicionais sobre a série (ex: banco 80°, rest-pause, drop set)
  TextColumn get observacoes => text().nullable()();

  /// Esforço percebido (1 a 10)
  RealColumn get rpe => real().nullable()();

  /// Repetições em reserva (0 a 5)
  IntColumn get rir => integer().nullable()();
}

/// Perfil do usuário (única linha)
@DataClassName('UserProfile')
class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().nullable()();
  RealColumn get pesoAtual => real().nullable()();
  RealColumn get altura => real().nullable()();
}

/// Peso corporal registrado por semana (semana começa na segunda-feira)
@DataClassName('WeeklyWeight')
class WeeklyWeights extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// "2025-W23" — chave de semana
  TextColumn get semana => text()();

  RealColumn get peso => real()();

  /// Data exata do registro
  TextColumn get data => text()();
}

/// Planejamento semanal (Quadro de segunda a domingo)
@DataClassName('WeeklySchedule')
class WeeklySchedules extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Segunda-feira, Terça-feira, etc.
  TextColumn get diaSemana => text()();

  /// ID do dia de treino associado (null = descanso)
  IntColumn get dayId => integer().nullable().references(WorkoutDays, #id)();
}

/// Metas do usuário (peso corporal ou carga de exercício)
@DataClassName('Goal')
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get tipo => text()(); // "peso" | "carga"
  TextColumn get exercicioNome => text().nullable()();
  IntColumn get exercicioId =>
      integer().nullable().references(Exercises, #id)();
  RealColumn get valorAlvo => real()();
  RealColumn get valorInicial => real().nullable()();
  TextColumn get dataCriacao => text()();
  BoolColumn get concluido => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Registro de medidas corporais (peso, gordura %, massa magra, IMC, circunferências, fotos)
@DataClassName('BodyMeasurement')
class BodyMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get data => text()(); // ISO 8601 ex: "2026-06-12"

  // Health Connect aligned fields
  RealColumn get peso => real().nullable()();
  RealColumn get gorduraPercentual => real().nullable()();
  RealColumn get massaMagra => real().nullable()();
  RealColumn get imc => real().nullable()();

  // Circunferências (opcionais, em cm)
  RealColumn get peito => real().nullable()();
  RealColumn get cintura => real().nullable()();
  RealColumn get bracoEsquerdo => real().nullable()();
  RealColumn get bracoDireito => real().nullable()();
  RealColumn get coxaEsquerda => real().nullable()();
  RealColumn get coxaDireita => real().nullable()();
  RealColumn get panturrilhaEsquerda => real().nullable()();
  RealColumn get panturrilhaDireita => real().nullable()();

  // Foto de progresso
  TextColumn get fotoPath => text().nullable()();
}

/// Registro de sessões de cárdio (esteira, elíptico, escada, bicicleta, etc.)
@DataClassName('Cardio')
class Cardios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get data => text()(); // ISO 8601 ex: "2026-06-12T14:00:00"
  TextColumn get tipo =>
      text()(); // Esteira, Bicicleta, Escada, Elíptico, Corrida de Rua, Outro
  IntColumn get duracaoSegundos => integer()();
  RealColumn get distanciaKm => real().nullable()();
  IntColumn get calorias => integer().nullable()();
  TextColumn get intensidade => text().nullable()(); // Leve, Moderada, Alta
}

// ═══════════════════════════════════════════════════════════════════
// DAOs
// ═══════════════════════════════════════════════════════════════════

@DriftAccessor(tables: [Exercises, WorkoutDayExercises])
class ExerciseDao extends DatabaseAccessor<AppDatabase>
    with _$ExerciseDaoMixin {
  ExerciseDao(super.db);

  // ── Queries ────────────────────────────────────────────────────

  Stream<List<Exercise>> watchAll() => select(exercises).watch();

  Future<List<Exercise>> getAll() => select(exercises).get();

  Future<Exercise?> getById(int id) =>
      (select(exercises)..where((e) => e.id.equals(id))).getSingleOrNull();

  // ── Exercícios de um dia, ordenados ────────────────────────────

  Future<List<Exercise>> getExercisesForDay(int dayId) async {
    final query = select(workoutDayExercises).join([
      innerJoin(
        exercises,
        exercises.id.equalsExp(workoutDayExercises.exerciseId),
      ),
    ])
      ..where(workoutDayExercises.dayId.equals(dayId))
      ..orderBy([OrderingTerm.asc(workoutDayExercises.ordem)]);

    final rows = await query.get();
    final catalog = await ExerciseCatalog.load();
    final result = <Exercise>[];
    for (final row in rows) {
      final exercise = row.readTable(exercises);
      if (exercise.link?.trim().isNotEmpty == true) {
        result.add(exercise);
        continue;
      }
      final reference = catalog.enrich({
        'nome': exercise.nome,
        'equipamento': exercise.equipamento
      })['link'] as String?;
      if (reference == null) {
        result.add(exercise);
        continue;
      }
      final changed = await (update(exercises)
            ..where((e) =>
                e.id.equals(exercise.id) &
                (e.link.isNull() | e.link.equals(exercise.link ?? ''))))
          .write(ExercisesCompanion(link: Value(reference)));
      result.add(changed > 0
          ? exercise.copyWith(link: Value(reference))
          : (await getById(exercise.id) ?? exercise));
    }
    return result;
  }

  // ── Writes ─────────────────────────────────────────────────────

  Future<int> insertExercise(ExercisesCompanion entry) =>
      into(exercises).insert(entry);

  Future<bool> updateExercise(Exercise entry) =>
      update(exercises).replace(entry);

  Future<int> deleteExercise(int id) =>
      (delete(exercises)..where((e) => e.id.equals(id))).go();

  Future<void> incrementVezesFeito(int exerciseId) async {
    await (update(exercises)..where((e) => e.id.equals(exerciseId))).write(
      ExercisesCompanion(
        vezesFeito: Value(
          ((await getById(exerciseId))?.vezesFeito ?? 0) + 1,
        ),
      ),
    );
  }

  Future<void> deleteUnusedExercises() async {
    final dayExs = await db.select(db.workoutDayExercises).get();
    final logExs = await db.select(db.exerciseLogs).get();
    final usedIds = {
      ...dayExs.map((e) => e.exerciseId),
      ...logExs.map((e) => e.exerciseId),
    };

    final query = delete(exercises);
    if (usedIds.isNotEmpty) {
      query.where((e) => e.id.isNotIn(usedIds.toList()));
    }
    await query.go();
  }

  // ── Day exercise links ──────────────────────────────────────────

  Future<int> linkExerciseToDay(WorkoutDayExercisesCompanion entry) =>
      into(workoutDayExercises).insert(entry);

  Future<int> unlinkExerciseFromDay(int dayId, int exerciseId) =>
      (delete(workoutDayExercises)
            ..where(
              (de) => de.dayId.equals(dayId) & de.exerciseId.equals(exerciseId),
            ))
          .go();

  Future<void> updateExercisesOrder(List<WorkoutDayExercise> links) async {
    await transaction(() async {
      for (final link in links) {
        await update(workoutDayExercises).replace(link);
      }
    });
  }
}

@DriftAccessor(
  tables: [
    WorkoutSplits,
    WorkoutDays,
    WorkoutDayExercises,
    WorkoutSessions,
    ExerciseLogs,
    WeeklySchedules
  ],
)
class WorkoutDao extends DatabaseAccessor<AppDatabase> with _$WorkoutDaoMixin {
  WorkoutDao(super.db);

  // ── Splits ─────────────────────────────────────────────────────

  Stream<List<WorkoutSplit>> watchSplits() => select(workoutSplits).watch();

  Future<WorkoutSplit?> getActiveSplit() =>
      (select(workoutSplits)..where((s) => s.ativo.equals(true)))
          .getSingleOrNull();

  Future<int> insertSplit(WorkoutSplitsCompanion entry) =>
      into(workoutSplits).insert(entry);

  /// Desativa todos e ativa o splitId informado (atomic via transaction)
  Future<void> setActiveSplit(int splitId) async {
    await transaction(() async {
      // Atualiza todas as linhas: chamar `update(table).write(...)` sem `where`
      // para desativar todos os splits.
      await update(workoutSplits)
          .write(const WorkoutSplitsCompanion(ativo: Value(false)));
      await (update(workoutSplits)..where((s) => s.id.equals(splitId)))
          .write(const WorkoutSplitsCompanion(ativo: Value(true)));
    });
  }

  // ── Days ───────────────────────────────────────────────────────

  Future<List<WorkoutDay>> getDaysForSplit(int splitId) => (select(workoutDays)
        ..where((d) => d.splitId.equals(splitId))
        ..orderBy([(d) => OrderingTerm.asc(d.letra)]))
      .get();

  Stream<List<WorkoutDay>> watchDaysForSplit(int splitId) =>
      (select(workoutDays)
            ..where((d) => d.splitId.equals(splitId))
            ..orderBy([(d) => OrderingTerm.asc(d.letra)]))
          .watch();

  Future<WorkoutDay?> getDayById(int? id) {
    if (id == null) return Future.value(null);
    return (select(workoutDays)..where((d) => d.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertDay(WorkoutDaysCompanion entry) =>
      into(workoutDays).insert(entry);

  Future<bool> updateDay(WorkoutDay entry) =>
      update(workoutDays).replace(entry);

  // ── Sessions ───────────────────────────────────────────────────

  Future<int> insertSession(WorkoutSessionsCompanion entry) =>
      into(workoutSessions).insert(entry);

  Future<void> finishSession(int sessionId, int durationSeconds) async {
    await (update(workoutSessions)..where((s) => s.id.equals(sessionId)))
        .write(WorkoutSessionsCompanion(
      status: const Value('concluido'),
      // Teto defensivo: dias corridos nunca viram duracao de treino.
      duracaoSegundos: Value(clampFinishedDuration(durationSeconds)),
    ));
  }

  Future<void> cancelSession(int sessionId) async {
    await (update(workoutSessions)..where((s) => s.id.equals(sessionId)))
        .write(const WorkoutSessionsCompanion(status: Value('cancelado')));
  }

  Future<WorkoutSession?> getActiveSession() => (select(workoutSessions)
        ..where((s) => s.status.equals('em_andamento'))
        ..limit(1))
      .getSingleOrNull();

  Future<WorkoutSession?> getPreviousCompletedSession(
          int dayId, int currentSessionId) =>
      (select(workoutSessions)
            ..where((s) =>
                s.dayId.equals(dayId) &
                s.status.equals('concluido') &
                s.id.equals(currentSessionId).not())
            ..orderBy([(s) => OrderingTerm.desc(s.data)])
            ..limit(1))
          .getSingleOrNull();

  Stream<WorkoutSession?> watchActiveSession() => (select(workoutSessions)
        ..where((s) => s.status.equals('em_andamento'))
        ..limit(1))
      .watchSingleOrNull();

  Future<void> deleteSession(int sessionId) async {
    await transaction(() async {
      await (delete(exerciseLogs)..where((l) => l.sessionId.equals(sessionId)))
          .go();
      await (delete(workoutSessions)..where((s) => s.id.equals(sessionId)))
          .go();
    });
  }

  Stream<List<WorkoutSession>> watchRecentSessions({int limit = 20}) =>
      (select(workoutSessions)
            ..orderBy([(s) => OrderingTerm.desc(s.data)])
            ..limit(limit))
          .watch();

  Stream<List<WorkoutSession>> watchCompletedSessions() =>
      (select(workoutSessions)
            ..where((s) => s.status.equals('concluido'))
            ..orderBy([(s) => OrderingTerm.desc(s.data)]))
          .watch();

  Future<List<WorkoutSession>> getRecentSessions({int limit = 20}) =>
      (select(workoutSessions)
            ..orderBy([(s) => OrderingTerm.desc(s.data)])
            ..limit(limit))
          .get();

  Future<void> deleteSplit(int splitId) async {
    await transaction(() async {
      final days = await (select(workoutDays)
            ..where((d) => d.splitId.equals(splitId)))
          .get();
      final dayIds = days.map((d) => d.id).toList();

      if (dayIds.isNotEmpty) {
        // Remove referências a estes dias no planejamento semanal
        await (update(weeklySchedules)..where((s) => s.dayId.isIn(dayIds)))
            .write(
          const WeeklySchedulesCompanion(dayId: Value(null)),
        );
      }

      for (final day in days) {
        // Dissocia as sessões concluídas deste dia para preservá-las no histórico e calendário
        await (update(workoutSessions)..where((s) => s.dayId.equals(day.id)))
            .write(
          const WorkoutSessionsCompanion(dayId: Value(null)),
        );
        await (delete(workoutDayExercises)
              ..where((de) => de.dayId.equals(day.id)))
            .go();
        await (delete(workoutDays)..where((d) => d.id.equals(day.id))).go();
      }
      await (delete(workoutSplits)..where((s) => s.id.equals(splitId))).go();
    });
  }

  Future<int> addSplit(String type) async {
    return await transaction(() async {
      String name = '';
      if (type == 'ABC') {
        name = 'Divisão ABC (Básico)';
      } else if (type == 'ABCD') {
        name = 'Divisão ABCD (Intermediário)';
      } else if (type == 'ABCDE') {
        name = 'Divisão ABCDE (Avançado)';
      } else {
        final existingCustom = await (select(workoutSplits)
              ..where((s) => s.tipo.equals('CUSTOM')))
            .get();
        name = 'Personalizado ${existingCustom.length + 1}';
      }

      // Se já existir esse tipo (exceto CUSTOM), apenas ativa e retorna
      if (type != 'CUSTOM') {
        final existing = await (select(workoutSplits)
              ..where((s) => s.tipo.equals(type)))
            .getSingleOrNull();
        if (existing != null) {
          await setActiveSplit(existing.id);
          return existing.id;
        }
      }

      // Desativa os outros splits
      await update(workoutSplits)
          .write(const WorkoutSplitsCompanion(ativo: Value(false)));

      final splitId = await into(workoutSplits).insert(
        WorkoutSplitsCompanion.insert(
          tipo: type,
          nome: name,
          ativo: const Value(true),
        ),
      );

      final allExs = await db.exerciseDao.getAll();
      final exerciseMap = {for (var e in allExs) e.nome: e.id};

      if (type == 'ABC') {
        final dayA = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'A', nome: 'Peito, Ombro e Tríceps'),
        );
        final abcAExercises = [
          'Supino Reto',
          'Supino Inclinado',
          'Desenvolvimento',
          'Elevação Lateral',
          'Tríceps Corda'
        ];
        for (var i = 0; i < abcAExercises.length; i++) {
          final exId = exerciseMap[abcAExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayA, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayB = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'B', nome: 'Costas e Bíceps'),
        );
        final abcBExercises = [
          'Puxada Alta',
          'Remada Curvada',
          'Remada Unilateral (Serrote)',
          'Rosca Direta',
          'Rosca Martelo'
        ];
        for (var i = 0; i < abcBExercises.length; i++) {
          final exId = exerciseMap[abcBExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayB, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayC = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'C', nome: 'Perna e Core'),
        );
        final abcCExercises = [
          'Agachamento Livre',
          'Leg Press',
          'Cadeira Extensora',
          'Mesa Flexora',
          'Abdominal Supra'
        ];
        for (var i = 0; i < abcCExercises.length; i++) {
          final exId = exerciseMap[abcCExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayC, exerciseId: exId, ordem: i),
            );
          }
        }
      } else if (type == 'ABCD') {
        final dayA = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'A', nome: 'Peito e Tríceps'),
        );
        final abcdAExercises = [
          'Supino Reto',
          'Supino Inclinado',
          'Crucifixo Máquina',
          'Tríceps Corda',
          'Tríceps Testa'
        ];
        for (var i = 0; i < abcdAExercises.length; i++) {
          final exId = exerciseMap[abcdAExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayA, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayB = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'B', nome: 'Costas e Bíceps'),
        );
        final abcdBExercises = [
          'Puxada Alta',
          'Remada Curvada',
          'Remada Unilateral (Serrote)',
          'Rosca Direta',
          'Rosca Martelo'
        ];
        for (var i = 0; i < abcdBExercises.length; i++) {
          final exId = exerciseMap[abcdBExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayB, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayC = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'C', nome: 'Ombro e Core'),
        );
        final abcdCExercises = [
          'Desenvolvimento',
          'Elevação Lateral',
          'Crucifixo Invertido',
          'Abdominal Supra',
          'Prancha'
        ];
        for (var i = 0; i < abcdCExercises.length; i++) {
          final exId = exerciseMap[abcdCExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayC, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayD = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'D', nome: 'Perna Completa'),
        );
        final abcdDExercises = [
          'Agachamento Livre',
          'Leg Press',
          'Cadeira Extensora',
          'Mesa Flexora',
          'Gêmeos Sentado'
        ];
        for (var i = 0; i < abcdDExercises.length; i++) {
          final exId = exerciseMap[abcdDExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayD, exerciseId: exId, ordem: i),
            );
          }
        }
      } else if (type == 'ABCDE') {
        final dayA = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'A', nome: 'Peito'),
        );
        final abcdeAExercises = [
          'Supino Reto',
          'Supino Inclinado',
          'Crucifixo Máquina'
        ];
        for (var i = 0; i < abcdeAExercises.length; i++) {
          final exId = exerciseMap[abcdeAExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayA, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayB = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'B', nome: 'Costas'),
        );
        final abcdeBExercises = [
          'Puxada Alta',
          'Remada Curvada',
          'Remada Unilateral (Serrote)'
        ];
        for (var i = 0; i < abcdeBExercises.length; i++) {
          final exId = exerciseMap[abcdeBExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayB, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayC = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'C', nome: 'Ombro'),
        );
        final abcdeCExercises = [
          'Desenvolvimento',
          'Elevação Lateral',
          'Crucifixo Invertido'
        ];
        for (var i = 0; i < abcdeCExercises.length; i++) {
          final exId = exerciseMap[abcdeCExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayC, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayD = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'D', nome: 'Perna'),
        );
        final abcdeDExercises = [
          'Agachamento Livre',
          'Leg Press',
          'Cadeira Extensora',
          'Mesa Flexora',
          'Gêmeos Sentado'
        ];
        for (var i = 0; i < abcdeDExercises.length; i++) {
          final exId = exerciseMap[abcdeDExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayD, exerciseId: exId, ordem: i),
            );
          }
        }

        final dayE = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'E', nome: 'Braços (Bíceps e Tríceps)'),
        );
        final abcdeEExercises = [
          'Rosca Direta',
          'Rosca Martelo',
          'Tríceps Corda',
          'Tríceps Testa',
          'Abdominal Supra'
        ];
        for (var i = 0; i < abcdeEExercises.length; i++) {
          final exId = exerciseMap[abcdeEExercises[i]];
          if (exId != null) {
            await into(workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                  dayId: dayE, exerciseId: exId, ordem: i),
            );
          }
        }
      } else if (type == 'CUSTOM') {
        await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
              splitId: splitId, letra: 'A', nome: 'Meu Treino A'),
        );
      }

      return splitId;
    });
  }

  // ── Weekly Schedule ──────────────────────────────────────────

  Future<List<WeeklySchedule>> getWeeklySchedule() =>
      select(weeklySchedules).get();

  Stream<List<WeeklySchedule>> watchWeeklySchedule() =>
      select(weeklySchedules).watch();

  Future<void> updateWeeklyDay(int scheduleId, int? dayId) async {
    await (update(weeklySchedules)..where((s) => s.id.equals(scheduleId)))
        .write(
      WeeklySchedulesCompanion(
        dayId: Value(dayId),
      ),
    );
  }

  Future<void> seedWeeklySchedule() async {
    final existing = await getWeeklySchedule();
    if (existing.isEmpty) {
      final dias = [
        'Segunda-feira',
        'Terça-feira',
        'Quarta-feira',
        'Quinta-feira',
        'Sexta-feira',
        'Sábado',
        'Domingo',
      ];
      for (final dia in dias) {
        await into(weeklySchedules).insert(
          WeeklySchedulesCompanion.insert(
            diaSemana: dia,
            dayId: const Value(null),
          ),
        );
      }
    }
  }

  // ── Import / Export Rotina (JSON) ──────────────────────────────

  Future<Map<String, dynamic>> exportWorkoutSplit(int splitId) async {
    final split = await (select(workoutSplits)
          ..where((s) => s.id.equals(splitId)))
        .getSingle();
    final days = await (select(workoutDays)
          ..where((d) => d.splitId.equals(splitId))
          ..orderBy([(d) => OrderingTerm.asc(d.letra)]))
        .get();

    final daysJson = <Map<String, dynamic>>[];
    for (final day in days) {
      final dayExs = await db.exerciseDao.getExercisesForDay(day.id);
      final listExsJson = <Map<String, dynamic>>[];
      for (final ex in dayExs) {
        listExsJson.add({
          'nome': ex.nome,
          'grupoMuscular': ex.grupoMuscular,
          'link': ex.link,
          'isUnilateral': ex.isUnilateral,
          'equipamento': ex.equipamento,
          'tempoDescansoSegundos': ex.tempoDescansoSegundos,
          'volume': ex.volume,
          'observacoes': ex.observacoes,
          'referenceImage': ex.referenceImage,
          'trainingMode': ex.trainingMode,
          'measurementType': ex.measurementType,
        });
      }
      daysJson.add({
        'letra': day.letra,
        'nome': day.nome,
        'exercises': listExsJson,
        'coverImage': day.coverImage,
      });
    }

    return {
      'version': 1,
      'nome': split.nome,
      'tipo': split.tipo,
      'days': daysJson,
    };
  }

  Future<int> importWorkoutSplit(Map<String, dynamic> data,
      {bool preservePrescription = false}) async {
    final catalog = await ExerciseCatalog.load();
    return await transaction(() async {
      final nome = data['nome'] ?? 'Treino Importado';
      final tipo = data['tipo'] ?? 'CUSTOM';

      // Criar o split desativado
      final splitId = await into(workoutSplits).insert(
        WorkoutSplitsCompanion.insert(
          nome: nome,
          tipo: tipo,
          ativo: const Value(false),
        ),
      );

      final days = data['days'] as List<dynamic>? ?? [];
      for (final dayData in days) {
        final letra = dayData['letra'] ?? 'A';
        final nomeDia = dayData['nome'] ?? 'Treino';

        final dayId = await into(workoutDays).insert(
          WorkoutDaysCompanion.insert(
            splitId: splitId,
            letra: letra,
            nome: nomeDia,
            coverImage: Value(dayData['coverImage'] as String?),
          ),
        );

        final exercises = dayData['exercises'] as List<dynamic>? ?? [];
        for (var i = 0; i < exercises.length; i++) {
          final exData =
              catalog.enrich(Map<String, dynamic>.from(exercises[i]));
          final exNome = exData['nome'] ?? '';
          final requestedMode = exData['trainingMode'] == 'calistenia' ||
                  (exData['trainingMode'] == null &&
                      (data['focus'] == 'calistenia' ||
                          data['modalidade'] == 'calistenia'))
              ? 'calistenia'
              : 'musculacao';
          final requestedMeasure =
              ['reps', 'seconds', 'meters'].contains(exData['measurementType'])
                  ? exData['measurementType'] as String
                  : 'reps';
          if (exNome.isEmpty) continue;

          // Verificar se o exercício já existe pelo nome exato (case insensitive)
          var existingEx = await (select(db.exercises)
                ..where((e) => e.nome.collate(Collate.noCase).equals(exNome))
                ..limit(1))
              .getSingleOrNull();

          if (preservePrescription &&
              existingEx != null &&
              (existingEx.volume != exData['volume'] ||
                  existingEx.tempoDescansoSegundos !=
                      (exData['tempoDescansoSegundos'] ?? 90) ||
                  existingEx.equipamento !=
                      (exData['equipamento'] ?? 'Livre') ||
                  existingEx.observacoes != exData['observacoes'])) {
            existingEx = null;
          }
          if (existingEx != null &&
              exData['referenceImage'] != null &&
              existingEx.referenceImage != exData['referenceImage'])
            existingEx = null;
          if (existingEx != null &&
              (existingEx.trainingMode != requestedMode ||
                  existingEx.measurementType != requestedMeasure))
            existingEx = null;
          if (existingEx != null &&
              exData['link'] != null &&
              existingEx.link != exData['link']) existingEx = null;
          int exId;
          if (existingEx != null) {
            exId = existingEx.id;
          } else {
            exId = await into(db.exercises).insert(
              ExercisesCompanion.insert(
                nome: exNome,
                trainingMode: Value(requestedMode),
                measurementType: Value(requestedMeasure),
                grupoMuscular: exData['grupoMuscular'] ?? 'Geral',
                link: Value(exData['link']),
                referenceImage: Value(exData['referenceImage'] as String?),
                isUnilateral: Value(exData['isUnilateral'] ?? false),
                equipamento: Value(exData['equipamento'] ?? 'Livre'),
                tempoDescansoSegundos:
                    Value(exData['tempoDescansoSegundos'] ?? 90),
                volume: Value(exData['volume']),
                observacoes: Value(exData['observacoes']),
              ),
            );
          }

          // Vincular o exercício ao dia de treino
          await into(workoutDayExercises).insert(
            WorkoutDayExercisesCompanion.insert(
              dayId: dayId,
              exerciseId: exId,
              ordem: i,
            ),
          );
        }
      }

      return splitId;
    });
  }
}

@DriftAccessor(tables: [ExerciseLogs, WorkoutSessions])
class LogDao extends DatabaseAccessor<AppDatabase> with _$LogDaoMixin {
  LogDao(super.db);

  Future<int> insertLog(ExerciseLogsCompanion entry) =>
      into(exerciseLogs).insert(entry);

  Future<List<ExerciseLog>> getLogsForSession(int sessionId) =>
      (select(exerciseLogs)
            ..where((l) => l.sessionId.equals(sessionId))
            ..orderBy([(l) => OrderingTerm.asc(l.serie)]))
          .get();

  Future<List<ExerciseLog>> getLogsForExerciseLastWeeks(
    int exerciseId, {
    int weeks = 8,
  }) async {
    final cutoff =
        DateTime.now().subtract(Duration(days: weeks * 7)).toIso8601String();
    final query = select(exerciseLogs).join([
      innerJoin(db.workoutSessions,
          db.workoutSessions.id.equalsExp(exerciseLogs.sessionId))
    ])
      ..where(exerciseLogs.exerciseId.equals(exerciseId) &
          exerciseLogs.data.isBiggerOrEqualValue(cutoff) &
          exerciseLogs.concluido.equals(true) &
          db.workoutSessions.status.equals('concluido'))
      ..orderBy([
        OrderingTerm.asc(exerciseLogs.data),
        OrderingTerm.asc(exerciseLogs.serie)
      ]);

    final rows = await query.get();
    return rows.map((row) => row.readTable(exerciseLogs)).toList();
  }

  Future<List<ExerciseLog>> getLastLogsForExercise(int exerciseId,
      {int? excludeSessionId}) async {
    // Busca a sessão mais recente onde esse exercício foi executado e concluído, excluindo a sessão atual se fornecida
    final query = select(exerciseLogs).join([
      innerJoin(db.workoutSessions,
          db.workoutSessions.id.equalsExp(exerciseLogs.sessionId))
    ])
      ..where(exerciseLogs.exerciseId.equals(exerciseId) &
          exerciseLogs.concluido.equals(true) &
          db.workoutSessions.status.equals('concluido') &
          (excludeSessionId != null
              ? exerciseLogs.sessionId.equals(excludeSessionId).not()
              : const Constant(true)))
      ..orderBy([OrderingTerm.desc(exerciseLogs.data)])
      ..limit(1);

    final row = await query.getSingleOrNull();
    if (row == null) return [];

    final latestLog = row.readTable(exerciseLogs);

    // Retorna todos os logs (séries) daquela mesma sessão para o exercício
    return (select(exerciseLogs)
          ..where((l) =>
              l.exerciseId.equals(exerciseId) &
              l.sessionId.equals(latestLog.sessionId) &
              l.concluido.equals(true))
          ..orderBy([(l) => OrderingTerm.asc(l.serie)]))
        .get();
  }

  Stream<List<ExerciseLog>> watchExerciseLogs(int exerciseId) {
    final query = select(exerciseLogs).join([
      innerJoin(db.workoutSessions,
          db.workoutSessions.id.equalsExp(exerciseLogs.sessionId))
    ])
      ..where(exerciseLogs.exerciseId.equals(exerciseId) &
          exerciseLogs.concluido.equals(true) &
          db.workoutSessions.status.equals('concluido'))
      ..orderBy([
        OrderingTerm.asc(exerciseLogs.data),
        OrderingTerm.asc(exerciseLogs.serie)
      ]);

    return query
        .watch()
        .map((rows) => rows.map((row) => row.readTable(exerciseLogs)).toList());
  }

  Future<int> deleteLog(int logId) =>
      (delete(exerciseLogs)..where((l) => l.id.equals(logId))).go();

  Future<int> updateLog(int logId, double peso, int reps, String? observacoes,
          {double? rpe, int? rir, String? equipamento}) =>
      (update(exerciseLogs)..where((l) => l.id.equals(logId))).write(
        ExerciseLogsCompanion(
          peso: Value(peso),
          repeticoes: Value(reps),
          observacoes: Value(observacoes),
          rpe: Value(rpe),
          rir: Value(rir),
          equipamento: Value(equipamento),
        ),
      );

  Future<int> updateLogSerie(int logId, int newSerie) =>
      (update(exerciseLogs)..where((l) => l.id.equals(logId))).write(
        ExerciseLogsCompanion(
          serie: Value(newSerie),
        ),
      );

  Future<void> deleteLogsForSessionExercise(int sessionId, int exerciseId) =>
      (delete(exerciseLogs)
            ..where((l) =>
                l.sessionId.equals(sessionId) &
                l.exerciseId.equals(exerciseId)))
          .go();

  /// Retorna o maior 1RM estimado (Epley) registrado anteriormente para o exercício.
  Future<double> getMax1RMForExercise(int exerciseId) async {
    final query = select(exerciseLogs).join([
      innerJoin(db.workoutSessions,
          db.workoutSessions.id.equalsExp(exerciseLogs.sessionId))
    ])
      ..where(exerciseLogs.exerciseId.equals(exerciseId) &
          exerciseLogs.concluido.equals(true) &
          db.workoutSessions.status.equals('concluido'));

    final rows = await query.get();
    if (rows.isEmpty) return 0.0;

    double max1RM = 0.0;
    for (final row in rows) {
      final log = row.readTable(exerciseLogs);
      if (log.trainingMetrics != null) continue;
      final oneRM = log.repeticoes == 1
          ? log.peso
          : log.peso * (1 + log.repeticoes / 30.0);
      if (oneRM > max1RM) {
        max1RM = oneRM;
      }
    }
    return max1RM;
  }

  /// Retorna o registro correspondente ao maior 1RM estimado (Epley) registrado para o exercício.
  Future<ExerciseLog?> getMax1RMLogForExercise(int exerciseId) async {
    final query = select(exerciseLogs).join([
      innerJoin(db.workoutSessions,
          db.workoutSessions.id.equalsExp(exerciseLogs.sessionId))
    ])
      ..where(exerciseLogs.exerciseId.equals(exerciseId) &
          exerciseLogs.concluido.equals(true) &
          db.workoutSessions.status.equals('concluido'));

    final rows = await query.get();
    if (rows.isEmpty) return null;

    double max1RM = 0.0;
    ExerciseLog? bestLog;
    for (final row in rows) {
      final log = row.readTable(exerciseLogs);
      if (log.trainingMetrics != null) continue;
      final oneRM = log.repeticoes == 1
          ? log.peso
          : log.peso * (1 + log.repeticoes / 30.0);
      if (oneRM > max1RM) {
        max1RM = oneRM;
        bestLog = log;
      }
    }
    return bestLog;
  }

  // ── Cálculo de volume ──────────────────────────────────────────

  /// Volume mecânico (kg × reps).
  /// Para unilateral com lado='ambos', multiplica por 2
  /// pois os dois lados foram trabalhados com o mesmo peso.
  static double calcularVolume(
    ExerciseLog log, {
    bool isUnilateral = false,
  }) {
    if (log.trainingMetrics != null) return 0;
    final base = log.peso * log.repeticoes;
    return (isUnilateral && log.lado == 'ambos') ? base * 2 : base;
  }
}

class ProfileDao {
  final AppDatabase db;
  ProfileDao(this.db);

  // ── Profile ────────────────────────────────────────────────────

  Future<UserProfile?> getProfile() =>
      (db.select(db.userProfiles)..limit(1)).getSingleOrNull();

  Stream<UserProfile?> watchProfile() =>
      (db.select(db.userProfiles)..limit(1)).watchSingleOrNull();

  Future<void> upsertProfile(UserProfilesCompanion entry) async {
    final existing = await getProfile();
    if (existing == null) {
      await db.into(db.userProfiles).insert(entry);
    } else {
      await (db.update(db.userProfiles)..where((p) => p.id.equals(existing.id)))
          .write(entry);
    }
  }

  // ── Weekly weights ─────────────────────────────────────────────

  Stream<List<WeeklyWeight>> watchWeeklyWeights() =>
      (db.select(db.weeklyWeights)
            ..orderBy([(w) => OrderingTerm.asc(w.semana)]))
          .watch();

  Future<WeeklyWeight?> getWeightForWeek(String weekKey) =>
      (db.select(db.weeklyWeights)..where((w) => w.semana.equals(weekKey)))
          .getSingleOrNull();

  Future<void> upsertWeeklyWeight(String weekKey, double peso) async {
    final now = DateTime.now().toIso8601String();
    await db.into(db.weeklyWeights).insert(
          WeeklyWeightsCompanion.insert(
            semana: weekKey,
            peso: peso,
            data: now,
          ),
        );
  }

  // ── Body measurements ──────────────────────────────────────────

  Stream<List<BodyMeasurement>> watchAllMeasurements() =>
      (db.select(db.bodyMeasurements)
            ..orderBy([(m) => OrderingTerm.desc(m.data)]))
          .watch();

  Future<List<BodyMeasurement>> getAllMeasurements() =>
      (db.select(db.bodyMeasurements)
            ..orderBy([(m) => OrderingTerm.desc(m.data)]))
          .get();

  Future<BodyMeasurement?> getMeasurementById(int id) =>
      (db.select(db.bodyMeasurements)..where((m) => m.id.equals(id)))
          .getSingleOrNull();

  Future<BodyMeasurement?> getLatestMeasurement() =>
      (db.select(db.bodyMeasurements)
            ..orderBy([(m) => OrderingTerm.desc(m.data)])
            ..limit(1))
          .getSingleOrNull();

  Future<int> insertMeasurement(BodyMeasurementsCompanion entry) =>
      db.into(db.bodyMeasurements).insert(entry);

  Future<bool> updateMeasurement(BodyMeasurement entry) =>
      db.update(db.bodyMeasurements).replace(entry);

  Future<int> deleteMeasurement(int id) =>
      (db.delete(db.bodyMeasurements)..where((m) => m.id.equals(id))).go();
}

@DriftAccessor(tables: [Cardios])
class CardioDao extends DatabaseAccessor<AppDatabase> with _$CardioDaoMixin {
  CardioDao(super.db);

  Stream<List<Cardio>> watchAllCardios() =>
      (select(cardios)..orderBy([(c) => OrderingTerm.desc(c.data)])).watch();

  Future<List<Cardio>> getAllCardios() =>
      (select(cardios)..orderBy([(c) => OrderingTerm.desc(c.data)])).get();

  Future<int> insertCardio(CardiosCompanion entry) =>
      into(cardios).insert(entry);

  Future<void> updateCardio(Cardio entry) => update(cardios).replace(entry);

  Future<int> deleteCardio(int id) =>
      (db.delete(cardios)..where((c) => c.id.equals(id))).go();
}

// ═══════════════════════════════════════════════════════════════════
// DATABASE
// ═══════════════════════════════════════════════════════════════════

@DriftDatabase(
  tables: [
    Exercises,
    WorkoutSplits,
    WorkoutDays,
    WorkoutDayExercises,
    WorkoutSessions,
    ExerciseLogs,
    UserProfiles,
    WeeklyWeights,
    WeeklySchedules,
    Goals,
    BodyMeasurements,
    Cardios,
  ],
  daos: [ExerciseDao, WorkoutDao, LogDao, CardioDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  late final ProfileDao profileDao = ProfileDao(this);

  @override
  int get schemaVersion => 16;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDatabase(this);
        },
        onUpgrade: (m, from, to) async {
          if (from < 16) {
            await m.addColumn(exercises, exercises.trainingMode);
            await m.addColumn(exercises, exercises.measurementType);
            await m.addColumn(exerciseLogs, exerciseLogs.trainingMetrics);
          }
          if (from < 15) {
            await m.addColumn(exercises, exercises.referenceImage);
            await m.addColumn(workoutDays, workoutDays.coverImage);
          }

          if (from < 3) {
            // Recria todas as tabelas para garantir compatibilidade com as novas colunas e nomes de tabelas
            await customStatement('PRAGMA foreign_keys = OFF;');
            for (final table in allTables) {
              await m.drop(table);
            }
            await m.createAll();
            await _seedDatabase(this);
            await customStatement('PRAGMA foreign_keys = ON;');
          } else {
            if (from < 4) {
              // Apenas adiciona a coluna de volume sem perder os dados do usuário
              await m.addColumn(exercises, exercises.volume);
            }
            if (from < 5) {
              // Migração para remover a constraint UNIQUE de weekly_weights.semana
              await customStatement('PRAGMA foreign_keys = OFF;');
              await customStatement(
                  'ALTER TABLE weekly_weights RENAME TO weekly_weights_old;');
              await m.createTable(weeklyWeights);
              await customStatement(
                  'INSERT INTO weekly_weights (id, semana, peso, data) '
                  'SELECT id, semana, peso, data FROM weekly_weights_old;');
              await customStatement('DROP TABLE weekly_weights_old;');
              await customStatement('PRAGMA foreign_keys = ON;');
            }
            if (from < 6) {
              await m.addColumn(exerciseLogs, exerciseLogs.observacoes);
            }
            if (from < 7) {
              await m.addColumn(exercises, exercises.observacoes);
            }
            if (from < 8) {
              // Migração para tornar dayId em workout_sessions nullable
              // Também recria a tabela exercise_logs para restaurar a constraint que aponta para workout_sessions
              await customStatement('PRAGMA foreign_keys = OFF;');
              await customStatement(
                  'ALTER TABLE workout_sessions RENAME TO workout_sessions_old;');
              await customStatement(
                  'ALTER TABLE exercise_logs RENAME TO exercise_logs_old;');

              await m.createTable(workoutSessions);
              await m.createTable(exerciseLogs);

              await customStatement(
                  'INSERT INTO workout_sessions (id, day_id, data, status, duracao_segundos) '
                  'SELECT id, day_id, data, status, duracao_segundos FROM workout_sessions_old;');
              await customStatement(
                  'INSERT INTO exercise_logs (id, exercise_id, session_id, data, peso, repeticoes, serie, lado, concluido, equipamento, observacoes) '
                  'SELECT id, exercise_id, session_id, data, peso, repeticoes, serie, lado, concluido, equipamento, observacoes FROM exercise_logs_old;');

              await customStatement('DROP TABLE workout_sessions_old;');
              await customStatement('DROP TABLE exercise_logs_old;');
              await customStatement('PRAGMA foreign_keys = ON;');
            }
            if (from < 9) {
              // Correção para bancos que atualizaram para a versão 8 e ficaram com a constraint da exercise_logs quebrada
              await customStatement('PRAGMA foreign_keys = OFF;');
              await customStatement('DROP TABLE IF EXISTS exercise_logs_old;');
              await customStatement(
                  'ALTER TABLE exercise_logs RENAME TO exercise_logs_old;');
              await m.createTable(exerciseLogs);
              await customStatement(
                  'INSERT INTO exercise_logs (id, exercise_id, session_id, data, peso, repeticoes, serie, lado, concluido, equipamento, observacoes) '
                  'SELECT id, exercise_id, session_id, data, peso, repeticoes, serie, lado, concluido, equipamento, observacoes FROM exercise_logs_old;');
              await customStatement('DROP TABLE exercise_logs_old;');
              await customStatement('PRAGMA foreign_keys = ON;');
            }
            if (from < 10) {
              await m.createTable(goals);
            }
            if (from < 11) {
              await m.createTable(bodyMeasurements);
            }
            if (from < 12) {
              // Migra exercícios existentes de 'Perna' para os novos subgrupos específicos de forma inteligente
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Quadríceps' WHERE grupo_muscular = 'Perna' AND nome IN ('Agachamento Livre', 'Leg Press', 'Cadeira Extensora');");
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Posterior' WHERE grupo_muscular = 'Perna' AND nome IN ('Mesa Flexora');");
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Panturrilha' WHERE grupo_muscular = 'Perna' AND nome IN ('Gêmeos Sentado');");
              // Correspondência inteligente para exercícios customizados criados pelo usuário
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Panturrilha' WHERE grupo_muscular = 'Perna' AND (nome LIKE '%panturrilha%' OR nome LIKE '%gêmeos%' OR nome LIKE '%gemeos%' OR nome LIKE '%calf%');");
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Posterior' WHERE grupo_muscular = 'Perna' AND (nome LIKE '%flexor%' OR nome LIKE '%stiff%' OR nome LIKE '%posterior%' OR nome LIKE '%hamstring%' OR nome LIKE '%terra%');");
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Glúteo' WHERE grupo_muscular = 'Perna' AND (nome LIKE '%gluteo%' OR nome LIKE '%glúteo%' OR nome LIKE '%pélvica%' OR nome LIKE '%pelvica%' OR nome LIKE '%elevação%' OR nome LIKE '%elevacao%');");
              // Fallback para os restantes
              await customStatement(
                  "UPDATE exercises SET grupo_muscular = 'Quadríceps' WHERE grupo_muscular = 'Perna';");
            }
            if (from < 13) {
              await m.addColumn(exerciseLogs, exerciseLogs.rpe);
              await m.addColumn(exerciseLogs, exerciseLogs.rir);
            }
            if (from < 14) {
              await m.createTable(cardios);
            }
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');

          // Garantir que a tabela cardios exista (evita erros de migração no IndexedDB/WASM)
          try {
            await customStatement('SELECT 1 FROM cardios LIMIT 1;');
          } catch (_) {
            final migrator = Migrator(this);
            await migrator.createTable(cardios);
          }

          final allExs = await select(exercises).get();
          if (allExs.isEmpty) {
            await _seedDatabase(this);
          }
        },
      );

  static Uint8List? bytesToImport;

  static QueryExecutor _openConnection() {
    // driftDatabase() detecta automaticamente a plataforma:
    //   Android/iOS → SQLite nativo (via sqlite3_flutter_libs)
    //   Web         → WASM via IndexedDB/OPFS
    return driftDatabase(
      name: 'gym_tracker',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
        initializeDatabase: () async {
          if (bytesToImport != null) {
            final bytes = bytesToImport!;
            bytesToImport = null;
            return bytes;
          }
          final stored = getBackupBytesFromLocalStorage();
          if (stored != null) {
            return stored;
          }
          return null;
        },
      ),
    );
  }
}

Future<void> _seedDatabase(AppDatabase db) async {
  await db.transaction(() async {
    // 1. Cadastra Exercícios
    final exerciseIds = <String, int>{};

    final exercisesToInsert = [
      // Peito
      (
        nome: 'Supino Reto',
        grupo: 'Peito',
        equip: 'Barra',
        unilateral: false,
        descanso: 120
      ),
      (
        nome: 'Supino Inclinado',
        grupo: 'Peito',
        equip: 'Haltere',
        unilateral: false,
        descanso: 90
      ),
      (
        nome: 'Crucifixo Máquina',
        grupo: 'Peito',
        equip: 'Máquina',
        unilateral: false,
        descanso: 90
      ),
      // Costas
      (
        nome: 'Puxada Alta',
        grupo: 'Costas',
        equip: 'Máquina',
        unilateral: false,
        descanso: 90
      ),
      (
        nome: 'Remada Curvada',
        grupo: 'Costas',
        equip: 'Barra',
        unilateral: false,
        descanso: 90
      ),
      (
        nome: 'Remada Unilateral (Serrote)',
        grupo: 'Costas',
        equip: 'Haltere',
        unilateral: true,
        descanso: 90
      ),
      // Ombro
      (
        nome: 'Desenvolvimento',
        grupo: 'Ombro',
        equip: 'Haltere',
        unilateral: false,
        descanso: 90
      ),
      (
        nome: 'Elevação Lateral',
        grupo: 'Ombro',
        equip: 'Haltere',
        unilateral: true,
        descanso: 60
      ),
      (
        nome: 'Crucifixo Invertido',
        grupo: 'Ombro',
        equip: 'Haltere',
        unilateral: true,
        descanso: 60
      ),
      // Bíceps
      (
        nome: 'Rosca Direta',
        grupo: 'Bíceps',
        equip: 'Barra',
        unilateral: false,
        descanso: 60
      ),
      (
        nome: 'Rosca Martelo',
        grupo: 'Bíceps',
        equip: 'Haltere',
        unilateral: true,
        descanso: 60
      ),
      // Tríceps
      (
        nome: 'Tríceps Corda',
        grupo: 'Tríceps',
        equip: 'Cabo',
        unilateral: false,
        descanso: 60
      ),
      (
        nome: 'Tríceps Testa',
        grupo: 'Tríceps',
        equip: 'Barra',
        unilateral: false,
        descanso: 60
      ),
      // Quadríceps
      (
        nome: 'Agachamento Livre',
        grupo: 'Quadríceps',
        equip: 'Barra',
        unilateral: false,
        descanso: 120
      ),
      (
        nome: 'Leg Press',
        grupo: 'Quadríceps',
        equip: 'Máquina',
        unilateral: false,
        descanso: 120
      ),
      (
        nome: 'Cadeira Extensora',
        grupo: 'Quadríceps',
        equip: 'Máquina',
        unilateral: true,
        descanso: 90
      ),
      // Posterior
      (
        nome: 'Mesa Flexora',
        grupo: 'Posterior',
        equip: 'Máquina',
        unilateral: true,
        descanso: 90
      ),
      // Panturrilha
      (
        nome: 'Gêmeos Sentado',
        grupo: 'Panturrilha',
        equip: 'Máquina',
        unilateral: false,
        descanso: 60
      ),
      // Core
      (
        nome: 'Abdominal Supra',
        grupo: 'Core',
        equip: 'Peso Corporal',
        unilateral: false,
        descanso: 45
      ),
      (
        nome: 'Prancha',
        grupo: 'Core',
        equip: 'Peso Corporal',
        unilateral: false,
        descanso: 45
      ),
    ];

    for (final e in exercisesToInsert) {
      final id = await db.into(db.exercises).insert(
            ExercisesCompanion.insert(
              nome: e.nome,
              grupoMuscular: e.grupo,
              equipamento: Value(e.equip),
              isUnilateral: Value(e.unilateral),
              tempoDescansoSegundos: Value(e.descanso),
              vezesFeito: const Value(0),
            ),
          );
      exerciseIds[e.nome] = id;
    }

    final dias = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];
    for (final dia in dias) {
      await db.into(db.weeklySchedules).insert(
            WeeklySchedulesCompanion.insert(
              diaSemana: dia,
              dayId: const Value(null),
            ),
          );
    }
  });
}
