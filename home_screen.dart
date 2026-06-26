import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/stats_controller.dart';
import '../models/daily_quest.dart';
import '../models/habit.dart';
import '../widgets/achievements_section.dart';
import '../widgets/daily_quests_section.dart';
import '../widgets/habit_card.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/note_proof_dialog.dart';
import '../widgets/stats_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _showNoteProofDialog(BuildContext context, Habit habit) async {
    final controller = context.read<StatsController>();
    final note = await showNoteProofDialog(
      context,
      title: habit.title,
    );

    if (note == null) return;

    final success = await controller.submitNoteProof(habit.id, note);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Подтверждение принято. Награда готова.'
                : 'Не удалось подтвердить привычку.',
          ),
        ),
      );
  }

  Future<void> _handleHabitAction(BuildContext context, Habit habit) async {
    final controller = context.read<StatsController>();

    switch (habit.status) {
      case HabitStatus.idle:
        if (habit.proofType == ProofType.note) {
          await _showNoteProofDialog(context, habit);
          return;
        }

        final started = await controller.startTimerProof(habit.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                started
                    ? 'Таймер запущен: ${habit.title}'
                    : 'Сейчас нельзя запустить эту привычку.',
              ),
            ),
          );
        return;

      case HabitStatus.inProgress:
        return;

      case HabitStatus.rewardReady:
        final result = await controller.claimReward(habit.id);
        if (!context.mounted || !result.success) return;

        if (result.levelsGained > 0) {
          await showLevelUpDialog(context, result.newLevel);
        }

        if (!context.mounted) return;
        final unlocked = controller.takePendingUnlockedAchievements();
        final achievementMessage = unlocked.isNotEmpty
            ? ' • Достижение: ${unlocked.first.title}'
            : '';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Награда получена: +${result.xpGained} XP и +${result.restMinutesGained} мин. отдыха$achievementMessage',
              ),
            ),
          );
        return;

      case HabitStatus.completed:
        return;
    }
  }

  Future<void> _claimDailyQuest(BuildContext context, DailyQuest quest) async {
    final controller = context.read<StatsController>();
    final result = await controller.claimDailyQuest(quest.id);

    if (!context.mounted || !result.success) return;

    if (result.levelsGained > 0) {
      await showLevelUpDialog(context, result.newLevel);
    }

    if (!context.mounted) return;
    final unlocked = controller.takePendingUnlockedAchievements();
    final achievementMessage = unlocked.isNotEmpty
        ? ' • Достижение: ${unlocked.first.title}'
        : '';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Квест завершён: +${result.xpGained} XP и +${result.restMinutesGained} мин.$achievementMessage',
          ),
        ),
      );
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final controller = context.read<StatsController>();

    final bool? shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Сбросить прогресс?'),
          content: const Text(
            'Уровень, опыт, минуты отдыха, серия, инвентарь, история, достижения и прогресс привычек будут сброшены.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Сбросить'),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) return;

    await controller.resetProgress();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Прогресс сброшен.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<StatsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Персонаж'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Сбросить прогресс',
            onPressed: controller.isLoading
                ? null
                : () => _confirmResetProgress(context),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ListView(
                  children: [
                    StatsCard(
                      level: controller.level,
                      xp: controller.xp,
                      maxXp: StatsController.maxXp,
                      progress: controller.progress,
                      streak: controller.streak,
                      restMinutes: controller.restMinutes,
                    ),
                    const SizedBox(height: 20),
                    DailyQuestsSection(
                      quests: controller.dailyQuests,
                      onClaim: (quest) => _claimDailyQuest(context, quest),
                    ),
                    const SizedBox(height: 20),
                    AchievementsSection(
                      achievements: controller.achievements,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Привычки',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Сначала подтверди выполнение, потом отдельно забери награду.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(controller.habits.length, (index) {
                      final habit = controller.habits[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == controller.habits.length - 1 ? 0 : 12,
                        ),
                        child: HabitCard(
                          habit: habit,
                          remainingSeconds:
                              controller.remainingSecondsForHabit(habit.id),
                          onTap: habit.status == HabitStatus.inProgress ||
                                  habit.status == HabitStatus.completed
                              ? null
                              : () => _handleHabitAction(context, habit),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
    );
  }
}
