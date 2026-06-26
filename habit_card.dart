import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'soft_badge.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.remainingSeconds,
    required this.onTap,
  });

  final Habit habit;
  final int remainingSeconds;
  final VoidCallback? onTap;

  IconData _iconForHabit(HabitIconType iconType) {
    switch (iconType) {
      case HabitIconType.water:
        return Icons.water_drop_rounded;
      case HabitIconType.sport:
        return Icons.fitness_center_rounded;
      case HabitIconType.book:
        return Icons.menu_book_rounded;
    }
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _statusText() {
    switch (habit.status) {
      case HabitStatus.idle:
        return habit.proofType == ProofType.note
            ? 'Подтверждение заметкой'
            : 'Таймер ${habit.targetSeconds ~/ 60} мин';
      case HabitStatus.inProgress:
        return 'Идёт таймер ${_formatDuration(remainingSeconds)}';
      case HabitStatus.rewardReady:
        return 'Доказательство принято. Награда ждёт.';
      case HabitStatus.completed:
        return 'Выполнено сегодня';
    }
  }

  String _actionLabel() {
    switch (habit.status) {
      case HabitStatus.idle:
        return habit.proofType == ProofType.note ? 'Подтвердить' : 'Начать';
      case HabitStatus.inProgress:
        return _formatDuration(remainingSeconds);
      case HabitStatus.rewardReady:
        return 'Забрать';
      case HabitStatus.completed:
        return 'Готово';
    }
  }

  bool _isPrimaryAction() {
    return habit.status == HabitStatus.idle ||
        habit.status == HabitStatus.rewardReady;
  }

  @override
  Widget build(BuildContext context) {
    final completed = habit.status == HabitStatus.completed;
    final rewardReady = habit.status == HabitStatus.rewardReady;
    final inProgress = habit.status == HabitStatus.inProgress;

    final borderColor = rewardReady
        ? const Color(0xFF4F46E5).withOpacity(0.28)
        : completed
            ? const Color(0xFF1D9E62).withOpacity(0.20)
            : const Color(0xFFE6EAF0);

    final shadowColor = rewardReady
        ? const Color(0xFF4F46E5).withOpacity(0.10)
        : Colors.black.withOpacity(0.03);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: rewardReady ? 20 : 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: rewardReady
                  ? const Color(0xFFEEF2FF)
                  : completed
                      ? const Color(0xFFE9F8EF)
                      : const Color(0xFFF2F5FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _iconForHabit(habit.iconType),
              color: rewardReady
                  ? const Color(0xFF4F46E5)
                  : completed
                      ? const Color(0xFF1D9E62)
                      : const Color(0xFF4F46E5),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        habit.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    if (rewardReady)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'READY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF4F46E5),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _statusText(),
                  style: TextStyle(
                    fontSize: 13,
                    color: rewardReady
                        ? const Color(0xFF4F46E5)
                        : completed
                            ? const Color(0xFF1D9E62)
                            : const Color(0xFF6B7280),
                    fontWeight: rewardReady ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SoftBadge(label: '+${habit.xpReward} XP'),
                    SoftBadge(label: '+${habit.restMinutesReward} мин'),
                  ],
                ),
                if (habit.proofNote != null && habit.proofNote!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Заметка: ${habit.proofNote}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
                if (inProgress) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(minHeight: 6),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: rewardReady
                    ? const Color(0xFF4F46E5)
                    : _isPrimaryAction()
                        ? const Color(0xFF111827)
                        : const Color(0xFFE5E7EB),
                foregroundColor: _isPrimaryAction()
                    ? Colors.white
                    : const Color(0xFF6B7280),
                disabledBackgroundColor: const Color(0xFFE5E7EB),
                disabledForegroundColor: const Color(0xFF9CA3AF),
                padding: const EdgeInsets.symmetric(vertical: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _actionLabel(),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
