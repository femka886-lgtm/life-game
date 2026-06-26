import 'package:flutter/material.dart';

import '../models/daily_quest.dart';

class DailyQuestsSection extends StatelessWidget {
  const DailyQuestsSection({
    super.key,
    required this.quests,
    required this.onClaim,
  });

  final List<DailyQuest> quests;
  final ValueChanged<DailyQuest> onClaim;

  Color _accentForQuest(DailyQuestType type) {
    switch (type) {
      case DailyQuestType.completeHabits:
        return const Color(0xFF4F46E5);
      case DailyQuestType.earnRestMinutes:
        return const Color(0xFF0F9D7A);
      case DailyQuestType.buyReward:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _iconForQuest(DailyQuestType type) {
    switch (type) {
      case DailyQuestType.completeHabits:
        return Icons.task_alt_rounded;
      case DailyQuestType.earnRestMinutes:
        return Icons.schedule_rounded;
      case DailyQuestType.buyReward:
        return Icons.shopping_bag_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = quests.where((quest) => quest.isClaimed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Ежедневные квесты',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            Text(
              '$completed / ${quests.length}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 214,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: quests.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final quest = quests[index];
              final accent = _accentForQuest(quest.type);
              final canClaim = quest.isCompleted && !quest.isClaimed;

              return Container(
                width: 240,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: canClaim ? accent.withOpacity(0.30) : const Color(0xFFE6EAF0),
                  ),
                  boxShadow: canClaim
                      ? [
                          BoxShadow(
                            color: accent.withOpacity(0.08),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _iconForQuest(quest.type),
                            color: accent,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          quest.isClaimed ? 'Получено' : '${quest.progress}/${quest.target}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: quest.isClaimed ? accent : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      quest.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      quest.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: quest.progressRatio,
                        minHeight: 8,
                        color: accent,
                        backgroundColor: const Color(0xFFE9EEF5),
                      ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _QuestRewardChip(label: '+${quest.rewardXp} XP'),
                        _QuestRewardChip(label: '+${quest.rewardMinutes} мин'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: canClaim ? () => onClaim(quest) : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFE5E7EB),
                          disabledForegroundColor: const Color(0xFF9CA3AF),
                        ),
                        child: Text(
                          quest.isClaimed
                              ? 'Завершено'
                              : canClaim
                                  ? 'Забрать награду'
                                  : 'В процессе',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuestRewardChip extends StatelessWidget {
  const _QuestRewardChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}
