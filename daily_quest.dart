enum DailyQuestType {
  completeHabits,
  earnRestMinutes,
  buyReward,
}

class DailyQuest {
  const DailyQuest({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.target,
    required this.progress,
    required this.rewardXp,
    required this.rewardMinutes,
    this.isClaimed = false,
  });

  final String id;
  final String title;
  final String description;
  final DailyQuestType type;
  final int target;
  final int progress;
  final int rewardXp;
  final int rewardMinutes;
  final bool isClaimed;

  bool get isCompleted => progress >= target;
  double get progressRatio =>
      target == 0 ? 0.0 : ((progress / target).clamp(0.0, 1.0) as double);

  DailyQuest copyWith({
    String? id,
    String? title,
    String? description,
    DailyQuestType? type,
    int? target,
    int? progress,
    int? rewardXp,
    int? rewardMinutes,
    bool? isClaimed,
  }) {
    return DailyQuest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      rewardXp: rewardXp ?? this.rewardXp,
      rewardMinutes: rewardMinutes ?? this.rewardMinutes,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'target': target,
      'progress': progress,
      'rewardXp': rewardXp,
      'rewardMinutes': rewardMinutes,
      'isClaimed': isClaimed,
    };
  }

  factory DailyQuest.fromMap(Map<String, dynamic> map) {
    return DailyQuest(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      type: DailyQuestType.values.firstWhere(
        (value) => value.name == map['type'],
        orElse: () => DailyQuestType.completeHabits,
      ),
      target: (map['target'] as num?)?.toInt() ?? 1,
      progress: (map['progress'] as num?)?.toInt() ?? 0,
      rewardXp: (map['rewardXp'] as num?)?.toInt() ?? 0,
      rewardMinutes: (map['rewardMinutes'] as num?)?.toInt() ?? 0,
      isClaimed: map['isClaimed'] as bool? ?? false,
    );
  }
}
