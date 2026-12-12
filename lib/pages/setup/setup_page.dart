import '../../core/media/reference_video_page.dart';
// lib/pages/setup/setup_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/constants/equipment_options.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/decimal_input_formatter.dart';

class SetupPage extends ConsumerStatefulWidget {
  final int initialTab;
  const SetupPage({super.key, this.initialTab = 0});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CONFIGURAR APP'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primaryLight,
          unselectedLabelColor: context.onSurface,
          tabs: const [
            Tab(text: 'Exercícios', icon: Icon(Icons.fitness_center_rounded)),
            Tab(text: 'Meus Treinos', icon: Icon(Icons.calendar_month_rounded)),
            Tab(text: 'Rotina Semanal', icon: Icon(Icons.view_week_rounded)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _ExercisesSetupTab(),
          _RoutineSetupTab(),
          _WeeklyScheduleTab(),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────────────────────────

class _ExercisesSetupTab extends ConsumerStatefulWidget {
  const _ExercisesSetupTab();

  @override
  ConsumerState<_ExercisesSetupTab> createState() => _ExercisesSetupTabState();
}

class _ExercisesSetupTabState extends ConsumerState<_ExercisesSetupTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMuscle = 'Todos';
  String _selectedEquipment = 'Todos';

  static const _muscleGroups = [
    'Todos',
    'Peito',
    'Costas',
    'Ombro',
    'Tríceps',
    'Bíceps',
    'Quadríceps',
    'Posterior',
    'Panturrilha',
    'Core',
    'Glúteo'
  ];

  static const _equipments = [
    'Todos',
    'Livre',
    'Barra',
    'Haltere',
    'Cabo',
    'Máquina',
    'Smith',
    'Peso Corporal'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(allExercisesProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExerciseSheet(context, ref),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.onPrimary),
      ),
      body: Column(
        children: [
          // Painel de Busca e Filtros
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              border: Border(bottom: BorderSide(color: context.divider)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Campo de Busca
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar exercício por nome ou dica...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
                const SizedBox(height: 10),

                // Filtro de Músculo
                const Text(
                  'GRUPO MUSCULAR',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _muscleGroups.map((muscle) {
                      final isSelected = _selectedMuscle == muscle;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(muscle,
                              style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedMuscle = muscle;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Filtro de Equipamento
                const Text(
                  'EQUIPAMENTO',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _equipments.map((eq) {
                      final isSelected = _selectedEquipment == eq;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(eq, style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedEquipment = eq;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Lista de Exercícios Filtrada
          Expanded(
            child: exercisesAsync.when(
              data: (exercises) {
                // Filtrar localmente na memória
                final query = _searchController.text.trim().toLowerCase();
                final filtered = exercises.where((ex) {
                  final matchesQuery = query.isEmpty ||
                      ex.nome.toLowerCase().contains(query) ||
                      (ex.observacoes?.toLowerCase().contains(query) ?? false);
                  final matchesMuscle = _selectedMuscle == 'Todos' ||
                      ex.grupoMuscular == _selectedMuscle;
                  final matchesEquip = _selectedEquipment == 'Todos' ||
                      ex.equipamento == _selectedEquipment;
                  return matchesQuery && matchesMuscle && matchesEquip;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        exercises.isEmpty
                            ? 'Nenhum exercício cadastrado.'
                            : 'Nenhum exercício encontrado para os filtros selecionados.',
                        style: TextStyle(color: context.onSurface),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                // Agrupa por grupo muscular
                final grouped = <String, List<Exercise>>{};
                for (final ex in filtered) {
                  grouped.putIfAbsent(ex.grupoMuscular, () => []).add(ex);
                }

                final groups = grouped.keys.toList()..sort();

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: groups.length,
                  itemBuilder: (_, index) {
                    final group = groups[index];
                    final list = grouped[group]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 4),
                          child: Text(
                            group.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        ...list.map((ex) => Card(
                              child: ListTile(
                                onTap: () => _showAddExerciseSheet(context, ref,
                                    exercise: ex),
                                title: Text(ex.nome,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${ex.equipamento}${ex.volume != null && ex.volume!.isNotEmpty ? ' \u00b7 ${ex.volume}' : ''} \u00b7 ${ex.tempoDescansoSegundos}s descanso${ex.isUnilateral ? ' \u00b7 Unilateral' : ''}',
                                      style: AppTextStyles.mono(
                                          fontSize: 11,
                                          color: context.onSurface),
                                    ),
                                    if (ex.link != null &&
                                        ex.link!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      InkWell(
                                        onTap: () => openReferenceVideo(
                                            context, ex.link!,
                                            title: ex.nome),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.play_circle_outline,
                                                size: 16,
                                                color: context.accent),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Ver execução',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: context.accent,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  tooltip: 'Opções do exercício',
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showAddExerciseSheet(context, ref,
                                          exercise: ex);
                                    } else if (value == 'delete') {
                                      _confirmDelete(context, ref, ex);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(Icons.edit_outlined),
                                        title: Text('Editar'),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                            Icons.delete_outline_rounded,
                                            color: context.error),
                                        title: Text('Excluir',
                                            style: TextStyle(
                                                color: context.error)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Erro: $e')),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Exercise ex) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardColor,
        title: const Text('Excluir exerc\u00edcio?'),
        content: Text(
          'Deseja excluir "${ex.nome}"? Se ele estiver associado a algum dia de treino ou log, a opera\u00e7\u00e3o falhar\u00e1.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref.read(exerciseDaoProvider).deleteExercise(ex.id);
                ref.invalidate(allExercisesProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (_) {
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Falha: O exerc\u00edcio est\u00e1 em uso na rotina ou nos hist\u00f3ricos.',
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}

// \u2500\u2500\u2500 ABA DE GERENCIAMENTO DE ROTINAS \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

class _RoutineSetupTab extends ConsumerStatefulWidget {
  const _RoutineSetupTab();

  @override
  ConsumerState<_RoutineSetupTab> createState() => _RoutineSetupTabState();
}

class _RoutineSetupTabState extends ConsumerState<_RoutineSetupTab> {
  WorkoutDay? _selectedDay;

  void _editDay(BuildContext context, WorkoutDay day) {
    final letraCtrl = TextEditingController(text: day.letra);
    final nomeCtrl = TextEditingController(text: day.nome);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardColor,
        title: const Text('Editar Dia de Treino'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: letraCtrl,
              maxLength: 2,
              decoration: const InputDecoration(
                labelText: 'Letra (ex: A, B, C)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nomeCtrl,
              decoration: const InputDecoration(
                labelText: 'Nome / Músculos (ex: Peito e Tríceps)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final letra = letraCtrl.text.trim().toUpperCase();
              final nome = nomeCtrl.text.trim();
              if (letra.isEmpty || nome.isEmpty) return;

              final updatedDay = day.copyWith(letra: letra, nome: nome);
              await ref.read(workoutDaoProvider).updateDay(updatedDay);

              ref.invalidate(activeSplitDaysProvider);

              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {
                _selectedDay = updatedDay;
              });
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _addDay(
      BuildContext context, int splitId, List<WorkoutDay> existingDays) {
    String nextLetter = 'A';
    if (existingDays.isNotEmpty) {
      final lastLetter = existingDays.last.letra;
      if (lastLetter.isNotEmpty) {
        final lastLetterCode = lastLetter.codeUnitAt(0);
        if (lastLetterCode >= 65 && lastLetterCode < 90) {
          nextLetter = String.fromCharCode(lastLetterCode + 1);
        } else if (lastLetterCode >= 97 && lastLetterCode < 122) {
          nextLetter = String.fromCharCode(lastLetterCode + 1).toUpperCase();
        }
      }
    }
    final letraCtrl = TextEditingController(text: nextLetter);
    final nomeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardColor,
        title: const Text('Adicionar Dia de Treino'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: letraCtrl,
              maxLength: 2,
              decoration: const InputDecoration(
                labelText: 'Letra (ex: A, B, C)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nomeCtrl,
              decoration: const InputDecoration(
                labelText: 'Nome / Músculos (ex: Perna Completa)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final letra = letraCtrl.text.trim().toUpperCase();
              final nome = nomeCtrl.text.trim();
              if (letra.isEmpty || nome.isEmpty) return;

              await ref.read(workoutDaoProvider).insertDay(
                    WorkoutDaysCompanion.insert(
                      splitId: splitId,
                      letra: letra,
                      nome: nome,
                    ),
                  );

              ref.invalidate(activeSplitDaysProvider);

              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _deleteDay(
      BuildContext context, WorkoutDay day, List<WorkoutDay> allDays) {
    if (allDays.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('A divisão precisa ter pelo menos 1 dia de treino.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardColor,
        title: const Text('Excluir Dia de Treino?'),
        content: Text(
          'Deseja excluir permanentemente o "Dia ${day.letra} - ${day.nome}"? '
          'Todos os históricos de treinos executados neste dia serão perdidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final dayId = day.id;
              await ref.read(workoutDaoProvider).transaction(() async {
                final db = ref.read(databaseProvider);
                await (db.update(db.weeklySchedules)
                      ..where((s) => s.dayId.equals(dayId)))
                    .write(
                  const WeeklySchedulesCompanion(dayId: Value(null)),
                );
                await (db.delete(db.workoutDayExercises)
                      ..where((de) => de.dayId.equals(dayId)))
                    .go();
                await (db.update(db.workoutSessions)
                      ..where((s) => s.dayId.equals(dayId)))
                    .write(
                  const WorkoutSessionsCompanion(dayId: Value(null)),
                );
                await (db.delete(db.workoutDays)
                      ..where((d) => d.id.equals(dayId)))
                    .go();
              });

              ref.invalidate(activeSplitDaysProvider);

              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {
                _selectedDay = null;
              });
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daysAsync = ref.watch(activeSplitDaysProvider);

    return Scaffold(
      body: daysAsync.when(
        data: (days) {
          if (days.isEmpty) {
            return Center(
              child: Text(
                'Nenhum dia de treino cadastrado na divisão ativa.',
                style: TextStyle(color: context.onSurface),
              ),
            );
          }

          if (_selectedDay == null) {
            _selectedDay = days.first;
          } else {
            final idx = days.indexWhere((d) => d.id == _selectedDay!.id);
            if (idx != -1) {
              _selectedDay = days[idx];
            } else {
              _selectedDay = days.first;
            }
          }

          return Column(
            children: [
              // Seletor de dia
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  border: Border(bottom: BorderSide(color: context.divider)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Selecionar Dia:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: context.onBackground,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_rounded,
                                  color: AppColors.primaryLight, size: 20),
                              tooltip: 'Editar Dia',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                              onPressed: () => _editDay(context, _selectedDay!),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline_rounded,
                                  color: AppColors.primaryLight, size: 20),
                              tooltip: 'Adicionar Dia',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                              onPressed: () =>
                                  _addDay(context, _selectedDay!.splitId, days),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: AppColors.primaryLight, size: 20),
                              tooltip: 'Excluir Dia',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                              onPressed: () =>
                                  _deleteDay(context, _selectedDay!, days),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<WorkoutDay>(
                      initialValue: _selectedDay,
                      dropdownColor: context.cardColor,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: days
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(
                                  'Dia ${d.letra} - ${d.nome}',
                                  softWrap: true,
                                ),
                              ))
                          .toList(),
                      onChanged: (d) => setState(() => _selectedDay = d),
                    ),
                  ],
                ),
              ),

              // Lista de exerc\u00edcios vinculados ao dia selecionado
              Expanded(
                child: _RoutineExercisesList(day: _selectedDay!),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
      ),
    );
  }
}

class _RoutineExercisesList extends ConsumerStatefulWidget {
  final WorkoutDay day;
  const _RoutineExercisesList({required this.day});

  @override
  ConsumerState<_RoutineExercisesList> createState() =>
      _RoutineExercisesListState();
}

class _RoutineExercisesListState extends ConsumerState<_RoutineExercisesList> {
  List<Exercise> _exercises = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _RoutineExercisesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day.id != widget.day.id) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list =
        await ref.read(exerciseDaoProvider).getExercisesForDay(widget.day.id);
    setState(() {
      _exercises = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addExerciseToDay(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.onPrimary),
      ),
      body: _exercises.isEmpty
          ? Center(
              child: Text(
                'Nenhum exerc\u00edcio vinculado a este dia.',
                style: TextStyle(color: context.onSurface),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Text(
                    'Arraste e solte para reordenar os exerc\u00edcios do treino (toque para editar)',
                    style: TextStyle(fontSize: 11, color: context.onSurface),
                  ),
                ),
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: _exercises.length,
                    itemBuilder: (context, index) {
                      final ex = _exercises[index];
                      return Card(
                        key: ValueKey(ex.id),
                        child: ListTile(
                          onTap: () => _showAddExerciseSheet(
                            context,
                            ref,
                            exercise: ex,
                            onSaved: (_) => _load(),
                          ),
                          leading: Icon(Icons.drag_handle_rounded,
                              color: context.onSurface),
                          title: Text(ex.nome,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${ex.grupoMuscular} \u00b7 ${ex.equipamento}${ex.volume != null && ex.volume!.isNotEmpty ? ' \u00b7 ${ex.volume}' : ''} \u00b7 ${ex.tempoDescansoSegundos}s descanso${ex.isUnilateral ? ' \u00b7 Unilateral' : ''}',
                                style: AppTextStyles.mono(
                                    fontSize: 11, color: context.onSurface),
                              ),
                              if (ex.link != null && ex.link!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () => openReferenceVideo(
                                      context, ex.link!,
                                      title: ex.nome),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.play_circle_outline,
                                          size: 16, color: context.accent),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Ver execução',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: context.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Opções do exercício',
                            onSelected: (value) async {
                              if (value == 'edit') {
                                _showAddExerciseSheet(
                                  context,
                                  ref,
                                  exercise: ex,
                                  onSaved: (_) => _load(),
                                );
                              } else if (value == 'unlink') {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Desvincular exercício?'),
                                    content: Text(
                                        '"${ex.nome}" sai deste dia. O exercício continua no catálogo.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancelar'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Desvincular'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true) await _unlink(ex);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.edit_outlined),
                                  title: Text('Editar'),
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'unlink',
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.link_off_rounded),
                                  title: Text('Desvincular do dia'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    onReorder: _reorder,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _unlink(Exercise ex) async {
    await ref
        .read(exerciseDaoProvider)
        .unlinkExerciseFromDay(widget.day.id, ex.id);
    _load();
    ref.invalidate(activeSplitDaysProvider);
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    setState(() {
      final item = _exercises.removeAt(oldIndex);
      _exercises.insert(newIndex, item);
    });

    final db = ref.read(databaseProvider);
    await db.transaction(() async {
      await (db.delete(db.workoutDayExercises)
            ..where((de) => de.dayId.equals(widget.day.id)))
          .go();

      for (var i = 0; i < _exercises.length; i++) {
        await db.into(db.workoutDayExercises).insert(
              WorkoutDayExercisesCompanion.insert(
                dayId: widget.day.id,
                exerciseId: _exercises[i].id,
                ordem: i,
              ),
            );
      }
    });

    ref.invalidate(activeSplitDaysProvider);
  }

  void _showCreateAndLinkSheet(BuildContext context) {
    _showAddExerciseSheet(
      context,
      ref,
      onSaved: (newExerciseId) async {
        await ref.read(exerciseDaoProvider).linkExerciseToDay(
              WorkoutDayExercisesCompanion.insert(
                dayId: widget.day.id,
                exerciseId: newExerciseId,
                ordem: _exercises.length,
              ),
            );
        ref.invalidate(activeSplitDaysProvider);
        _load();
      },
    );
  }

  void _addExerciseToDay(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _LinkExerciseDialog(
        day: widget.day,
        currentExercises: _exercises,
        onLinked: () {
          _load();
        },
        onCreateAndLink: () {
          _showCreateAndLinkSheet(context);
        },
      ),
    );
  }
}

class _LinkExerciseDialog extends ConsumerStatefulWidget {
  final WorkoutDay day;
  final List<Exercise> currentExercises;
  final VoidCallback onLinked;
  final VoidCallback onCreateAndLink;

  const _LinkExerciseDialog({
    required this.day,
    required this.currentExercises,
    required this.onLinked,
    required this.onCreateAndLink,
  });

  @override
  ConsumerState<_LinkExerciseDialog> createState() =>
      _LinkExerciseDialogState();
}

class _LinkExerciseDialogState extends ConsumerState<_LinkExerciseDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMuscle = 'Todos';
  List<Exercise> _allExercises = [];
  bool _loading = true;

  static const _muscleGroups = [
    'Todos',
    'Peito',
    'Costas',
    'Ombro',
    'Tríceps',
    'Bíceps',
    'Quadríceps',
    'Posterior',
    'Panturrilha',
    'Core',
    'Glúteo'
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await ref.read(exerciseDaoProvider).getAll();
    if (mounted) {
      setState(() {
        _allExercises = all;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return AlertDialog(
        backgroundColor: context.cardColor,
        content: const SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final linkedIds = widget.currentExercises.map((e) => e.id).toSet();
    final unlinked =
        _allExercises.where((e) => !linkedIds.contains(e.id)).toList();

    // Filtragem local
    final query = _searchController.text.trim().toLowerCase();
    final filtered = unlinked.where((ex) {
      final matchesQuery = query.isEmpty ||
          ex.nome.toLowerCase().contains(query) ||
          (ex.observacoes?.toLowerCase().contains(query) ?? false);
      final matchesMuscle =
          _selectedMuscle == 'Todos' || ex.grupoMuscular == _selectedMuscle;
      return matchesQuery && matchesMuscle;
    }).toList();

    return AlertDialog(
      backgroundColor: context.cardColor,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg)),
      title: const Text('Vincular Exercício'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Campo de busca
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar exercício...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
            const SizedBox(height: 10),

            // Chips de grupo muscular
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _muscleGroups.map((muscle) {
                  final isSelected = _selectedMuscle == muscle;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(muscle, style: const TextStyle(fontSize: 10)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedMuscle = muscle;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),

            // Lista filtrada
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        unlinked.isEmpty
                            ? 'Todos os exercícios cadastrados já fazem parte deste dia de treino.'
                            : 'Nenhum exercício encontrado para os filtros selecionados.',
                        style: TextStyle(color: context.onSurface),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (_, index) {
                        final ex = filtered[index];
                        return ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          title: Text(ex.nome,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text(
                            '${ex.grupoMuscular} · ${ex.equipamento}${ex.volume != null && ex.volume!.isNotEmpty ? ' · ${ex.volume}' : ''}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: ex.link != null
                              ? const Icon(Icons.play_circle_fill_rounded,
                                  color: AppColors.warning, size: 18)
                              : null,
                          onTap: () async {
                            await ref
                                .read(exerciseDaoProvider)
                                .linkExerciseToDay(
                                  WorkoutDayExercisesCompanion.insert(
                                    dayId: widget.day.id,
                                    exerciseId: ex.id,
                                    ordem: widget.currentExercises.length,
                                  ),
                                );
                            widget.onLinked();
                            if (context.mounted) Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
            const Divider(),
            TextButton.icon(
              onPressed: () {
                widget.onCreateAndLink();
              },
              icon: const Icon(Icons.add,
                  color: AppColors.primaryLight, size: 16),
              label: const Text(
                'CRIAR NOVO E VINCULAR',
                style: TextStyle(
                  color: AppColors.primaryLight,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

// \u2500\u2500\u2500 DIALOG DE CADASTRO/EDI\u00c7\u00c3O DE EXERC\u00cdCIO \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

void _showAddExerciseSheet(
  BuildContext context,
  WidgetRef ref, {
  Exercise? exercise,
  void Function(int)? onSaved,
}) {
  final nameCtrl = TextEditingController(text: exercise?.nome ?? '');
  final restCtrl = TextEditingController(
      text: exercise?.tempoDescansoSegundos.toString() ?? '90');
  final linkCtrl = TextEditingController(text: exercise?.link ?? '');
  final volumeCtrl = TextEditingController(text: exercise?.volume ?? '');
  String group = exercise?.grupoMuscular ?? 'Peito';
  String equipment = exercise?.equipamento ?? 'Livre';
  bool unilateral = exercise?.isUnilateral ?? false;
  String trainingMode = exercise?.trainingMode ?? 'musculacao';
  String? nameError;
  String measurementType = exercise?.measurementType ?? 'reps';

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise == null
                          ? 'Novo Exerc\u00edcio'
                          : 'Editar Exerc\u00edcio',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameCtrl,
                      autofocus: exercise == null,
                      decoration: InputDecoration(
                        labelText: 'Nome do exercício',
                        errorText: nameError,
                      ),
                      onChanged: (_) {
                        if (nameError != null) {
                          setModalState(() => nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                        initialValue: trainingMode,
                        decoration: const InputDecoration(
                            labelText: 'Como registrar este exercício'),
                        items: const [
                          DropdownMenuItem(
                              value: 'musculacao',
                              child: Text('Musculação · carga e repetições')),
                          DropdownMenuItem(
                              value: 'calistenia',
                              child: Text(
                                  'Calistenia · repetições, tempo ou distância'))
                        ],
                        onChanged: (value) =>
                            setModalState(() => trainingMode = value!)),
                    if (trainingMode == 'calistenia') ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                          initialValue: measurementType,
                          decoration: const InputDecoration(
                              labelText: 'Métrica padrão'),
                          items: const [
                            DropdownMenuItem(
                                value: 'reps', child: Text('Repetições')),
                            DropdownMenuItem(
                                value: 'seconds', child: Text('Segundos')),
                            DropdownMenuItem(
                                value: 'meters', child: Text('Metros'))
                          ],
                          onChanged: (value) =>
                              setModalState(() => measurementType = value!)),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: group,
                            decoration: const InputDecoration(
                                labelText: 'Grupo Muscular'),
                            dropdownColor: context.cardColor,
                            items: {
                              group,
                              'Peito',
                              'Costas',
                              'Ombro',
                              'Tríceps',
                              'Bíceps',
                              'Quadríceps',
                              'Posterior',
                              'Panturrilha',
                              'Core',
                              'Glúteo'
                            }
                                .map((g) =>
                                    DropdownMenuItem(value: g, child: Text(g)))
                                .toList(),
                            onChanged: (v) => setModalState(() => group = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: equipment,
                            decoration:
                                const InputDecoration(labelText: 'Equipamento'),
                            dropdownColor: context.cardColor,
                            items: {
                              equipment,
                              ...equipmentOptions,
                            }
                                .map(
                                  (option) => DropdownMenuItem(
                                    value: option,
                                    child: Text(option),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setModalState(() => equipment = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: linkCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Link de Execu\u00e7\u00e3o (YouTube/etc)',
                        hintText: 'https://youtube.com/...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: volumeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Volume alvo',
                        hintText: 'Ex.: 3x12',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: restCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                                labelText: 'Descanso',
                                suffixText: 's',
                                suffixStyle: AppTextStyles.mono(
                                    fontSize: 12, color: context.onSurface)),
                            inputFormatters: [DecimalInputFormatter()],
                          ),
                        ),
                        const SizedBox(width: 20),
                        const Text('Unilateral:',
                            style: TextStyle(fontWeight: FontWeight.w500)),
                        Switch(
                          value: unilateral,
                          onChanged: (v) {
                            setModalState(() {
                              unilateral = v;
                              if (v && restCtrl.text == '90') {
                                restCtrl.text = '45';
                              } else if (!v && restCtrl.text == '45') {
                                restCtrl.text = '90';
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  final rest = int.tryParse(restCtrl.text) ?? 90;
                  final link = linkCtrl.text.trim();
                  final linkVal = link.isEmpty ? null : link;
                  final volume = volumeCtrl.text.trim();
                  final volumeVal = volume.isEmpty ? null : volume;
                  if (name.isEmpty) {
                    setModalState(
                        () => nameError = 'Informe o nome do exercício');
                    return;
                  }

                  int savedId;
                  if (exercise == null) {
                    savedId =
                        await ref.read(exerciseDaoProvider).insertExercise(
                              ExercisesCompanion.insert(
                                nome: name,
                                trainingMode: Value(trainingMode),
                                measurementType: Value(measurementType),
                                grupoMuscular: group,
                                equipamento: Value(equipment),
                                isUnilateral: Value(unilateral),
                                tempoDescansoSegundos: Value(rest),
                                link: Value(linkVal),
                                volume: Value(volumeVal),
                                vezesFeito: const Value(0),
                              ),
                            );
                  } else {
                    await ref.read(exerciseDaoProvider).updateExercise(
                          exercise.copyWith(
                            trainingMode: trainingMode,
                            measurementType: measurementType,
                            nome: name,
                            grupoMuscular: group,
                            equipamento: equipment,
                            isUnilateral: unilateral,
                            tempoDescansoSegundos: rest,
                            link: Value(linkVal),
                            volume: Value(volumeVal),
                            vezesFeito: exercise.vezesFeito,
                          ),
                        );
                    savedId = exercise.id;
                  }

                  ref.invalidate(allExercisesProvider);
                  if (onSaved != null) {
                    onSaved(savedId);
                  }

                  // ignore: use_build_context_synchronously
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(exercise == null
                    ? 'SALVAR EXERC\u00cdCIO'
                    : 'SALVAR ALTERA\u00c7\u00d5ES'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// \u2500\u2500\u2500 AUXILIAR PARA ABRIR LINKS \u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500

// ═══════════════════════════════════════════════════════════════════
// TAB DE PLANEJAMENTO SEMANAL (KANBAN / PAREAMENTO)
// ═══════════════════════════════════════════════════════════════════

class _WeeklyScheduleTab extends ConsumerStatefulWidget {
  const _WeeklyScheduleTab();

  @override
  ConsumerState<_WeeklyScheduleTab> createState() => _WeeklyScheduleTabState();
}

class _WeeklyScheduleTabState extends ConsumerState<_WeeklyScheduleTab> {
  int?
      _selectedWorkoutDayId; // null = none, -1 = rest, positive = workout day id

  @override
  Widget build(BuildContext context) {
    final scheduleAsync = ref.watch(weeklyScheduleProvider);
    final daysAsync = ref.watch(activeSplitDaysProvider);
    final splitAsync = ref.watch(activeSplitProvider);

    return splitAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Erro ao carregar: $err')),
      data: (activeSplit) {
        if (activeSplit == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      size: 64, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma Rotina Ativa',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: context.onBackground),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ative uma rotina na aba "Minhas Rotinas" para configurar seu planejamento semanal.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.onSurface),
                  ),
                ],
              ),
            ),
          );
        }

        return daysAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) =>
              Center(child: Text('Erro ao carregar dias: $err')),
          data: (workoutDays) {
            return scheduleAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  Center(child: Text('Erro ao carregar agenda: $err')),
              data: (schedules) {
                // Se schedules estiver vazio, tenta inicializar
                if (schedules.isEmpty) {
                  ref.read(workoutDaoProvider).seedWeeklySchedule();
                  return const Center(child: CircularProgressIndicator());
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PLANEJAMENTO SEMANAL',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryLight,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Toque em um treino abaixo para selecioná-lo e depois toque nos dias da semana para vinculá-lo rapidamente, ou use arrastar e soltar.',
                        style:
                            TextStyle(color: context.onSurface, fontSize: 13),
                      ),
                      const SizedBox(height: 20),

                      // ── Draggable & Selectable Workouts Row ──
                      Text(
                        'Treinos Disponíveis',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: context.onBackground),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: [
                          // Descanso Draggable/Selectable
                          _buildDraggableItem(
                            context: context,
                            label: 'Descanso ',
                            id: -1,
                            color: context.onSurface,
                          ),
                          // Workout Days
                          ...workoutDays.map((day) {
                            return _buildDraggableItem(
                              context: context,
                              label: 'Treino ${day.letra}: ${day.nome}',
                              id: day.id,
                              color: AppColors.getWorkoutColor(day.letra),
                            );
                          }),
                        ],
                      ),

                      if (_selectedWorkoutDayId != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.primaryLight,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _selectedWorkoutDayId == -1
                                      ? 'Modo Seleção Rápida: Toque em qualquer dia abaixo para defini-lo como Descanso.'
                                      : 'Modo Seleção Rápida: Toque nos dias abaixo para vincular o treino selecionado.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primaryLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(
                                    () => _selectedWorkoutDayId = null),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: context.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // ── Weekly Schedule Grid/List ──
                      Text(
                        'Agenda da Semana',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: context.onBackground),
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: schedules.length,
                        itemBuilder: (context, index) {
                          final schedule = schedules[index];
                          final assignedDay = workoutDays.firstWhere(
                            (d) => d.id == schedule.dayId,
                            orElse: () => const WorkoutDay(
                                id: -1, splitId: -1, letra: '', nome: ''),
                          );
                          final hasWorkout = assignedDay.id != -1;

                          return Padding(
                            key: ValueKey(schedule.id),
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: DragTarget<int>(
                              onWillAcceptWithDetails: (details) => true,
                              onAcceptWithDetails: (details) async {
                                final selectedId =
                                    details.data == -1 ? null : details.data;
                                await ref
                                    .read(workoutDaoProvider)
                                    .updateWeeklyDay(
                                      schedule.id,
                                      selectedId,
                                    );
                              },
                              builder: (context, candidateData, rejectedData) {
                                final isHovered = candidateData.isNotEmpty;
                                return GestureDetector(
                                  onTap: () async {
                                    if (_selectedWorkoutDayId != null) {
                                      final selectedId =
                                          _selectedWorkoutDayId == -1
                                              ? null
                                              : _selectedWorkoutDayId;
                                      await ref
                                          .read(workoutDaoProvider)
                                          .updateWeeklyDay(
                                            schedule.id,
                                            selectedId,
                                          );
                                    } else {
                                      _showDayAssignmentPicker(
                                        context,
                                        schedule,
                                        workoutDays,
                                      );
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isHovered
                                          ? AppColors.primary
                                              .withValues(alpha: 0.15)
                                          : context.cardColor,
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.md),
                                      border: Border.all(
                                        color: isHovered
                                            ? AppColors.primary
                                            : (hasWorkout
                                                ? AppColors.getWorkoutColor(
                                                        assignedDay.letra)
                                                    .withValues(alpha: 0.3)
                                                : context.onSurface
                                                    .withValues(alpha: 0.2)),
                                        width: isHovered ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Dia da Semana
                                        Expanded(
                                          flex: 2,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                schedule.diaSemana,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: context.onBackground,
                                                ),
                                              ),
                                              if (isHovered)
                                                const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 4.0),
                                                  child: Text(
                                                    'Solte para parear',
                                                    style: TextStyle(
                                                      color: AppColors
                                                          .primaryLight,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),

                                        // Treino Pareado ou Descanso
                                        Expanded(
                                          flex: 3,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              if (hasWorkout) ...[
                                                Flexible(
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                              .getWorkoutColor(
                                                                  assignedDay
                                                                      .letra)
                                                          .withValues(
                                                              alpha: 0.2),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      border: Border.all(
                                                          color: AppColors
                                                                  .getWorkoutColor(
                                                                      assignedDay
                                                                          .letra)
                                                              .withValues(
                                                                  alpha: 0.4)),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .fitness_center_rounded,
                                                            size: 14,
                                                            color: AppColors
                                                                .getWorkoutColor(
                                                                    assignedDay
                                                                        .letra)),
                                                        const SizedBox(
                                                            width: 6),
                                                        Flexible(
                                                          child: Text(
                                                            'Treino ${assignedDay.letra}: ${assignedDay.nome}',
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              color: AppColors
                                                                  .getWorkoutColor(
                                                                      assignedDay
                                                                          .letra),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                IconButton(
                                                  icon: Icon(Icons.clear,
                                                      size: 18,
                                                      color: context.onSurface),
                                                  onPressed: () async {
                                                    await ref
                                                        .read(
                                                            workoutDaoProvider)
                                                        .updateWeeklyDay(
                                                          schedule.id,
                                                          null,
                                                        );
                                                  },
                                                ),
                                              ] else ...[
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6),
                                                  decoration: BoxDecoration(
                                                    color: context.onSurface
                                                        .withValues(
                                                            alpha: 0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                          Icons
                                                              .nightlight_round,
                                                          size: 14,
                                                          color: context
                                                              .onSurface),
                                                      SizedBox(width: 6),
                                                      Text(
                                                        'Descanso ',
                                                        style: TextStyle(
                                                          color:
                                                              context.onSurface,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDraggableItem({
    required BuildContext context,
    required String label,
    required int id,
    required Color color,
  }) {
    final isSelected = _selectedWorkoutDayId == id;

    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width - 48,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        // Terroso tingido sobre a superficie: nunca fundo saturado de tela.
        color: color.withValues(alpha: isSelected ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: color,
          width: isSelected ? 2 : 1.25,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSelected) ...[
            Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 6),
          ] else ...[
            Icon(
              id == -1 ? Icons.nightlight_round : Icons.fitness_center_rounded,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              style: TextStyle(
                color: context.onBackground,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_selectedWorkoutDayId == id) {
            _selectedWorkoutDayId = null;
          } else {
            _selectedWorkoutDayId = id;
          }
        });
      },
      child: Draggable<int>(
        data: id,
        feedback: Opacity(
          opacity: 0.8,
          child: Material(
            color: Colors.transparent,
            child: chip,
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.4,
          child: chip,
        ),
        child: chip,
      ),
    );
  }

  void _showDayAssignmentPicker(
    BuildContext context,
    WeeklySchedule schedule,
    List<WorkoutDay> workoutDays,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Parear dia: ${schedule.diaSemana}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.onBackground,
                  ),
                ),
                const SizedBox(height: 16),

                // Opção de Descanso
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: context.onSurface,
                    child: Icon(Icons.nightlight_round,
                        color: AppColors.onPrimary),
                  ),
                  title: Text('Descanso / Folga',
                      style: TextStyle(color: context.onBackground)),
                  subtitle: Text('Dia focado em recuperação e hidratação ',
                      style: TextStyle(color: context.onSurface, fontSize: 12)),
                  trailing: schedule.dayId == null
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () async {
                    await ref
                        .read(workoutDaoProvider)
                        .updateWeeklyDay(schedule.id, null);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                Divider(color: context.onSurface),

                // Lista de Treinos
                ...workoutDays.map((day) {
                  final isSelected = schedule.dayId == day.id;
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.fitness_center_rounded,
                          color: AppColors.onPrimary),
                    ),
                    title: Text('Treino ${day.letra}',
                        style: TextStyle(
                            color: context.onBackground,
                            fontWeight: FontWeight.bold)),
                    subtitle: Text(day.nome,
                        style:
                            TextStyle(color: context.onSurface, fontSize: 12)),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle,
                            color: AppColors.primary)
                        : null,
                    onTap: () async {
                      await ref
                          .read(workoutDaoProvider)
                          .updateWeeklyDay(schedule.id, day.id);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
