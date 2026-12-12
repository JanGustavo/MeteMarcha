// lib/core/constants/achievements.dart

class AchievementLevel {
  final String name; // Bronze, Prata, Ouro
  final double value;

  const AchievementLevel({
    required this.name,
    required this.value,
  });
}

enum AchievementType {
  exercise1rm,
  exerciseSetsCount,
  totalWorkouts,
  weekStreak,
  totalVolumeTons,
  cardioSessionsCount,
  cardioMinutesCount,
  cardioDistanceKm,
}

class Achievement {
  final String id;
  final String title;
  final String shortTitle;
  final String description;
  final AchievementType type;
  final List<String>? keywords;
  final List<AchievementLevel> levels;
  const Achievement({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.type,
    this.keywords,
    required this.levels,
  });
}

const List<Achievement> achievements = [
  Achievement(
    id: 'bench_press',
    title: 'Monstro do Supino',
    shortTitle: 'Supino',
    description: 'Força máxima estimada no supino',
    type: AchievementType.exercise1rm,
    keywords: ['supino'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 60.0),
      AchievementLevel(name: 'Prata', value: 100.0),
      AchievementLevel(name: 'Ouro', value: 140.0),
    ],
  ),
  Achievement(
    id: 'squat',
    title: 'Rei do Agachamento',
    shortTitle: 'Agachamento',
    description: 'Força máxima estimada no agachamento',
    type: AchievementType.exercise1rm,
    keywords: ['agachamento'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 80.0),
      AchievementLevel(name: 'Prata', value: 120.0),
      AchievementLevel(name: 'Ouro', value: 160.0),
    ],
  ),
  Achievement(
    id: 'deadlift',
    title: 'Mestre do Terra',
    shortTitle: 'Terra',
    description: 'Força máxima estimada no terra',
    type: AchievementType.exercise1rm,
    keywords: ['terra'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 100.0),
      AchievementLevel(name: 'Prata', value: 150.0),
      AchievementLevel(name: 'Ouro', value: 200.0),
    ],
  ),
  Achievement(
    id: 'biceps',
    title: 'Levantando o Mundo',
    shortTitle: 'Bíceps',
    description: 'Força máxima estimada em roscas/bíceps',
    type: AchievementType.exercise1rm,
    keywords: ['rosca', 'biceps', 'bíceps'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 20.0),
      AchievementLevel(name: 'Prata', value: 40.0),
      AchievementLevel(name: 'Ouro', value: 60.0),
    ],
  ),
  Achievement(
    id: 'back',
    title: 'Mais Largo que a Porta',
    shortTitle: 'Costas',
    description: 'Força máxima estimada em puxadas/remadas',
    type: AchievementType.exercise1rm,
    keywords: ['puxada', 'remada', 'barra fixa', 'pulldown'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 60.0),
      AchievementLevel(name: 'Prata', value: 90.0),
      AchievementLevel(name: 'Ouro', value: 120.0),
    ],
  ),
  Achievement(
    id: 'calves',
    title: 'No Sapatinho',
    shortTitle: 'Panturrilha',
    description: 'Força máxima estimada na panturrilha',
    type: AchievementType.exercise1rm,
    keywords: ['panturrilha', 'gemeos', 'gêmeos'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 45.0),
      AchievementLevel(name: 'Prata', value: 80.0),
      AchievementLevel(name: 'Ouro', value: 120.0),
    ],
  ),
  Achievement(
    id: 'abs',
    title: 'É pra Trincar',
    shortTitle: 'Abdômen',
    description: 'Total de séries de abdômen concluídas',
    type: AchievementType.exerciseSetsCount,
    keywords: ['abdominal', 'infra', 'supra', 'prancha'],
    levels: [
      AchievementLevel(name: 'Bronze', value: 30.0),
      AchievementLevel(name: 'Prata', value: 100.0),
      AchievementLevel(name: 'Ouro', value: 250.0),
    ],
  ),
  Achievement(
    id: 'workouts_count',
    title: 'Consistência de Aço',
    shortTitle: 'Treinos',
    description: 'Complete sessões de treino',
    type: AchievementType.totalWorkouts,
    levels: [
      AchievementLevel(name: 'Bronze', value: 10.0),
      AchievementLevel(name: 'Prata', value: 50.0),
      AchievementLevel(name: 'Ouro', value: 100.0),
    ],
  ),
  Achievement(
    id: 'week_streak',
    title: 'Ritmo constante',
    shortTitle: 'Semanas',
    description:
        'Uma semana ativa com ao menos um treino concluído; dias de descanso fazem parte',
    type: AchievementType.weekStreak,
    levels: [
      AchievementLevel(name: 'Bronze', value: 3.0),
      AchievementLevel(name: 'Prata', value: 6.0),
      AchievementLevel(name: 'Ouro', value: 12.0),
    ],
  ),
  Achievement(
    id: 'total_volume',
    title: 'Trator Humano',
    shortTitle: 'Volume',
    description: 'Volume total acumulado em toneladas',
    type: AchievementType.totalVolumeTons,
    levels: [
      AchievementLevel(name: 'Bronze', value: 10.0),
      AchievementLevel(name: 'Prata', value: 50.0),
      AchievementLevel(name: 'Ouro', value: 200.0),
    ],
  ),
  Achievement(
    id: 'cardio_distance',
    title: 'Maratonista das Ruas',
    shortTitle: 'Distância Cárdio',
    description: 'Distância total acumulada de cárdio em Km',
    type: AchievementType.cardioDistanceKm,
    levels: [
      AchievementLevel(name: 'Bronze', value: 20.0),
      AchievementLevel(name: 'Prata', value: 100.0),
      AchievementLevel(name: 'Ouro', value: 500.0),
    ],
  ),
  Achievement(
    id: 'cardio_duration',
    title: 'Fôlego Infinito',
    shortTitle: 'Tempo Cárdio',
    description: 'Tempo total acumulado fazendo cárdio em minutos',
    type: AchievementType.cardioMinutesCount,
    levels: [
      AchievementLevel(name: 'Bronze', value: 120.0),
      AchievementLevel(name: 'Prata', value: 600.0),
      AchievementLevel(name: 'Ouro', value: 2400.0),
    ],
  ),
  Achievement(
    id: 'cardio_sessions',
    title: 'Coração Blindado',
    shortTitle: 'Sessões Cárdio',
    description: 'Total de sessões de cárdio concluídas',
    type: AchievementType.cardioSessionsCount,
    levels: [
      AchievementLevel(name: 'Bronze', value: 10.0),
      AchievementLevel(name: 'Prata', value: 50.0),
      AchievementLevel(name: 'Ouro', value: 150.0),
    ],
  ),
];
