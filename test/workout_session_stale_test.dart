import 'dart:ffi';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_tracker/core/database/app_database.dart'
    hide isNull, isNotNull;
import 'package:gym_tracker/core/providers/providers.dart';
import 'package:gym_tracker/core/theme/app_theme.dart';
import 'package:gym_tracker/pages/workout/workout_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/open.dart';

Future<AppDatabase> _seedDb(DateTime sessionStart) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  final dao = db.workoutDao;
  final exDao = db.exerciseDao;
  final splitId = await dao.insertSplit(
    WorkoutSplitsCompanion.insert(nome: 'ABC', tipo: 'ABC'),
  );
  final dayId = await dao.insertDay(
    WorkoutDaysCompanion.insert(
        splitId: splitId, letra: 'A', nome: 'Peito e Tríceps'),
  );
  final exId = await exDao.insertExercise(
    ExercisesCompanion.insert(
      nome: 'Supino reto com barra',
      grupoMuscular: 'Peito',
      equipamento: const Value('Barra'),
      tempoDescansoSegundos: const Value(90),
    ),
  );
  await exDao.linkExerciseToDay(
    WorkoutDayExercisesCompanion.insert(
        dayId: dayId, exerciseId: exId, ordem: 0),
  );
  await dao.insertSession(
    WorkoutSessionsCompanion.insert(
      dayId: Value(dayId),
      data: sessionStart.toIso8601String(),
    ),
  );
  return db;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    open.overrideFor(OperatingSystem.linux,
        () => DynamicLibrary.open('/usr/lib/x86_64-linux-gnu/libsqlite3.so.0'));
  });

  // Sem pumpAndSettle: o cronometro de sessao (Timer 1s) nunca assenta.
  // Alterna pump (fake) com runAsync (deixa o isolate do drift responder).
  Future<void> settleShort(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
    }
  }

  Future<void> pumpSession(WidgetTester tester, AppDatabase db) async {
    final session =
        await tester.runAsync(() => db.workoutDao.getActiveSession());
    expect(session, isNotNull);
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.dark,
        home: WorkoutPage(
          dayId: session!.dayId!,
          dayName: 'Dia A - Peito e Tríceps',
          sessionId: session.id,
        ),
      ),
    ));
    await settleShort(tester);
  }

  testWidgets('retomar sessao vencida pergunta continuar/descartar',
      (tester) async {
    final db = await _seedDb(DateTime.now().subtract(const Duration(days: 8)));
    addTearDown(db.close);
    await tester.runAsync(() => db.select(db.exercises).get());
    await pumpSession(tester, db);
    expect(find.text('Treino antigo aberto'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 6)));
    await settleShort(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Supino reto com barra'), findsOneWidget);
  });

  testWidgets('descartar sessao vencida cancela e sai a tela', (tester) async {
    final db = await _seedDb(DateTime.now().subtract(const Duration(days: 2)));
    addTearDown(db.close);
    await tester.runAsync(() => db.select(db.exercises).get());
    await pumpSession(tester, db);
    expect(find.text('Treino antigo aberto'), findsOneWidget);
    await tester.tap(find.text('Descartar'));
    await settleShort(tester);
    expect(tester.takeException(), isNull);
    final session =
        await tester.runAsync(() => db.workoutDao.getActiveSession());
    expect(session, isNull);
  });
}
