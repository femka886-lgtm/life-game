import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/achievement.dart';
import '../models/daily_quest.dart';
import '../models/game_log.dart';
import '../models/habit.dart';
import '../models/shop_item.dart';

class HabitCompleteResult {
  const HabitCompleteResult({
    required this.wasCompleted,
    required this.xpGained,
    required this.restMinutesGained,
    required this.levelsGained,
    required this.newLevel,
    required this.currentStreak,
  });

  final bool wasCompleted;
  final int xpGained;
  final int restMinutesGained;
  final int levelsGained;
  final int newLevel;
  final int currentStreak;
}

class RewardClaimResult {
  const RewardClaimResult({
    required this.success,
    required this.xpGained,
    required this.restMinutesGained,
    required this.levelsGained,
    required this.newLevel,
  });

  final bool success;
  final int xpGained;
  final int restMinutesGained;
  final int levelsGained;
  final int newLevel;
}

class StatsController extends ChangeNotifier {
  StatsController();

  static const int maxXp = 100;
  static const int maxLogs = 100;

  static const String levelKey = 'level';
  static const String xpKey = 'xp';
  static const String restMinutesKey = 'rest_minutes';
  static const String legacyGoldKey = 'gold';
  static const String streakKey = 'streak';
  static const String lastOpenedDateKey = 'last_opened_date';
  static const String lastRewardDateKey = 'last_rewarded_date';
  static const String legacyLastCompletedDateKey = 'last_completed_date';
  static const String habitsStateKey = 'habits_state';
  static const String dailyQuestsStateKey = 'daily_quests_state';
  static const String inventoryItemIdsKey = 'inventory_item_ids';
  static const String gameLogsKey = 'game_logs';
  static const String achievementsStateKey = 'achievements_state';
  static const String totalClaimedHabitsKey = 'total_claimed_habits';
  static const String totalPurchasesKey = 'total_purchases';
  static const String totalUsesKey = 'total_uses';
  static const String totalWaterClaimsKey = 'total_water_claims';
  static const String activeTimerHabitIdKey = 'active_timer_habit_id';
  static const String timerEndAtKey = 'timer_end_at';

  SharedPreferences? _prefs;
  Timer? _timer;

  int _level = 1;
  int _xp = 0;
  int _restMinutes = 0;
  int _streak = 0;
  bool _isLoading = true;
  DateTime? _lastOpenedDate;
  DateTime? _lastRewardDate;
  List<Habit> _habits = [];
  List<DailyQuest> _dailyQuests = [];
  List<ShopItem> _shopItems = [];
  List<String> _inventoryItemIds = [];
  List<GameLog> _logs = [];
  List<Achievement> _achievements = [];
  List<Achievement> _pendingUnlockedAchievements = [];
  int _totalClaimedHabits = 0;
  int _totalPurchases = 0;
  int _totalUses = 0;
  int _totalWaterClaims = 0;
  String? _activeTimerHabitId;
  DateTime? _timerEndAt;

  int get level => _level;
  int get xp => _xp;
  int get restMinutes => _restMinutes;
  int get streak => _streak;
  bool get isLoading => _isLoading;
  double get progress => _xp / maxXp;
  List<Habit> get habits => List.unmodifiable(_habits);
  List<DailyQuest> get dailyQuests => List.unmodifiable(_dailyQuests);
  List<ShopItem> get shopItems => List.unmodifiable(_shopItems);
  List<String> get inventoryItemIds => List.unmodifiable(_inventoryItemIds);
  int get inventoryCount => _inventoryItemIds.length;
  List<GameLog> get logs => List.unmodifiable(_logs);
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<Habit> _createDefaultHabits() {
    return const [
      Habit(
        id: 'water',
        title: 'Выпить стакан воды',
        xpReward: 10,
        restMinutesReward: 5,
        iconType: HabitIconType.water,
        proofType: ProofType.note,
      ),
      Habit(
        id: 'sport',
        title: 'Сделать 10 минут зарядки',
        xpReward: 30,
        restMinutesReward: 15,
        iconType: HabitIconType.sport,
        proofType: ProofType.timer,
        targetSeconds: 600,
      ),
      Habit(
        id: 'book',
        title: 'Почитать 15 минут',
        xpReward: 25,
        restMinutesReward: 10,
        iconType: HabitIconType.book,
        proofType: ProofType.timer,
        targetSeconds: 900,
      ),
    ];
  }

  List<DailyQuest> _createDefaultDailyQuests() {
    return const [
      DailyQuest(
        id: 'complete_2_habits',
        title: 'Закрой 2 привычки',
        description: 'Подтверди и забери награду за две привычки за день.',
        type: DailyQuestType.completeHabits,
        target: 2,
        progress: 0,
        rewardXp: 20,
        rewardMinutes: 10,
      ),
      DailyQuest(
        id: 'earn_20_rest',
        title: 'Заработай 20 минут отдыха',
        description: 'Накопи 20 минут отдыха за подтверждённые привычки.',
        type: DailyQuestType.earnRestMinutes,
        target: 20,
        progress: 0,
        rewardXp: 15,
        rewardMinutes: 5,
      ),
      DailyQuest(
        id: 'buy_1_reward',
        title: 'Купи 1 награду',
        description: 'Потрать заработанные минуты в магазине хотя бы один раз.',
        type: DailyQuestType.buyReward,
        target: 1,
        progress: 0,
        rewardXp: 15,
        rewardMinutes: 0,
      ),
    ];
  }

  List<ShopItem> _createDefaultShopItems() {
    return const [
      ShopItem(
        id: 'series',
        title: 'Серия сериала',
        description: 'Один эпизод любимого сериала без чувства вины.',
        price: 30,
      ),
      ShopItem(
        id: 'snack',
        title: 'Вкусняшка',
        description: 'Маленькая награда: десерт, кофе или любимый снек.',
        price: 40,
      ),
      ShopItem(
        id: 'games',
        title: '1 час видеоигр',
        description: 'Честно заработанный игровой час для отдыха.',
        price: 60,
      ),
    ];
  }

  List<Achievement> _createDefaultAchievements() {
    return const [
      Achievement(
        id: 'first_habit',
        title: 'Первый шаг',
        description: 'Получи первую награду за подтверждённую привычку.',
        type: AchievementType.firstHabit,
      ),
      Achievement(
        id: 'streak_3',
        title: 'Железная серия',
        description: 'Поддерживай серию 3 дня подряд.',
        type: AchievementType.streak3,
      ),
      Achievement(
        id: 'streak_7',
        title: 'Неделя дисциплины',
        description: 'Поддерживай серию 7 дней подряд.',
        type: AchievementType.streak7,
      ),
      Achievement(
        id: 'buy_3_rewards',
        title: 'Покупатель',
        description: 'Купи 3 награды в магазине.',
        type: AchievementType.buy3Rewards,
      ),
      Achievement(
        id: 'use_5_rewards',
        title: 'Герой отдыха',
        description: 'Используй 5 наград из инвентаря.',
        type: AchievementType.use5Rewards,
      ),
      Achievement(
        id: 'water_5',
        title: 'Гидрация',
        description: 'Подтверди привычку с водой 5 раз.',
        type: AchievementType.water5,
      ),
    ];
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day);
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;

    final parts = value.split('-');
    if (parts.length != 3) return null;

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);

    if (year == null || month == null || day == null) return null;

    return DateTime.utc(year, month, day);
  }

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  ShopItem? getShopItemById(String itemId) {
    try {
      return _shopItems.firstWhere((item) => item.id == itemId);
    } catch (_) {
      return null;
    }
  }

  List<Achievement> takePendingUnlockedAchievements() {
    final result = List<Achievement>.from(_pendingUnlockedAchievements);
    _pendingUnlockedAchievements = [];
    return result;
  }

  int getPurchaseCountFor(String itemId) {
    return _inventoryItemIds.where((id) => id == itemId).length;
  }

  int remainingSecondsForHabit(String habitId) {
    if (_activeTimerHabitId != habitId || _timerEndAt == null) return 0;
    final remaining = _timerEndAt!.difference(DateTime.now()).inSeconds;
    return remaining < 0 ? 0 : remaining;
  }

  Future<void> loadProgress() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await _getPrefs();
    final today = _today();

    _shopItems = _createDefaultShopItems();
    _achievements = _loadAchievementsFromPrefs(prefs);
    _level = prefs.getInt(levelKey) ?? 1;
    _xp = prefs.getInt(xpKey) ?? 0;
    _restMinutes =
        prefs.getInt(restMinutesKey) ?? prefs.getInt(legacyGoldKey) ?? 0;
    _streak = prefs.getInt(streakKey) ?? 0;
    _totalClaimedHabits = prefs.getInt(totalClaimedHabitsKey) ?? 0;
    _totalPurchases = prefs.getInt(totalPurchasesKey) ?? 0;
    _totalUses = prefs.getInt(totalUsesKey) ?? 0;
    _totalWaterClaims = prefs.getInt(totalWaterClaimsKey) ?? 0;
    _logs = _decodeLogs(prefs.getStringList(gameLogsKey) ?? []);
    _inventoryItemIds = (prefs.getStringList(inventoryItemIdsKey) ?? [])
        .where((id) => getShopItemById(id) != null)
        .toList(growable: false);
    _lastOpenedDate = _parseDate(prefs.getString(lastOpenedDateKey));
    _lastRewardDate = _parseDate(prefs.getString(lastRewardDateKey)) ??
        _parseDate(prefs.getString(legacyLastCompletedDateKey));

    final isNewDay =
        _lastOpenedDate == null || !_isSameDay(_lastOpenedDate!, today);

    if (_lastRewardDate == null) {
      _streak = 0;
    } else if (today.difference(_lastRewardDate!).inDays > 1) {
      _streak = 0;
    }

    if (isNewDay) {
      _habits = _createDefaultHabits();
      _dailyQuests = _createDefaultDailyQuests();
      _clearTimerState();
    } else {
      _habits = _loadHabitsFromPrefs(prefs);
      _dailyQuests = _loadDailyQuestsFromPrefs(prefs);
      _activeTimerHabitId = prefs.getString(activeTimerHabitIdKey);
      final timerEndRaw = prefs.getString(timerEndAtKey);
      _timerEndAt = timerEndRaw == null ? null : DateTime.tryParse(timerEndRaw);
      _restoreTimerState();
    }

    _checkAchievements();
    _lastOpenedDate = today;
    await _saveAll();
    _pendingUnlockedAchievements = [];

    _isLoading = false;
    notifyListeners();
  }

  List<Habit> _loadHabitsFromPrefs(SharedPreferences prefs) {
    final defaults = _createDefaultHabits();
    final raw = prefs.getStringList(habitsStateKey) ?? [];
    if (raw.isEmpty) return defaults;

    final loadedById = <String, Habit>{};
    for (final item in raw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        final habit = Habit.fromMap(map);
        loadedById[habit.id] = habit;
      } catch (_) {
        // ignore broken entries
      }
    }

    return defaults.map((defaultHabit) {
      final loaded = loadedById[defaultHabit.id];
      if (loaded == null) return defaultHabit;
      return defaultHabit.copyWith(
        status: loaded.status,
        isCompletedToday: loaded.isCompletedToday,
        proofNote: loaded.proofNote,
        proofSubmittedAt: loaded.proofSubmittedAt,
      );
    }).toList(growable: false);
  }

  List<DailyQuest> _loadDailyQuestsFromPrefs(SharedPreferences prefs) {
    final defaults = _createDefaultDailyQuests();
    final raw = prefs.getStringList(dailyQuestsStateKey) ?? [];
    if (raw.isEmpty) return defaults;

    final loadedById = <String, DailyQuest>{};
    for (final item in raw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        final quest = DailyQuest.fromMap(map);
        loadedById[quest.id] = quest;
      } catch (_) {
        // ignore broken entries
      }
    }

    return defaults.map((defaultQuest) {
      final loaded = loadedById[defaultQuest.id];
      if (loaded == null) return defaultQuest;
      return defaultQuest.copyWith(
        progress: loaded.progress,
        isClaimed: loaded.isClaimed,
      );
    }).toList(growable: false);
  }

  List<Achievement> _loadAchievementsFromPrefs(SharedPreferences prefs) {
    final defaults = _createDefaultAchievements();
    final raw = prefs.getStringList(achievementsStateKey) ?? [];
    if (raw.isEmpty) return defaults;

    final loadedById = <String, Achievement>{};
    for (final item in raw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        final achievement = Achievement.fromMap(map);
        loadedById[achievement.id] = achievement;
      } catch (_) {
        // ignore broken entries
      }
    }

    return defaults.map((defaultAchievement) {
      final loaded = loadedById[defaultAchievement.id];
      if (loaded == null) return defaultAchievement;
      return defaultAchievement.copyWith(
        isUnlocked: loaded.isUnlocked,
        unlockedAt: loaded.unlockedAt,
      );
    }).toList(growable: false);
  }

  List<GameLog> _decodeLogs(List<String> rawLogs) {
    final result = <GameLog>[];

    for (final raw in rawLogs) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        result.add(GameLog.fromMap(map));
      } catch (_) {
        // ignore broken entries
      }
    }

    return result;
  }

  void _addLog(String message) {
    final log = GameLog(timestamp: DateTime.now(), message: message);
    _logs = [log, ..._logs];
    if (_logs.length > maxLogs) {
      _logs = _logs.take(maxLogs).toList(growable: false);
    }
  }

  void _checkAchievements() {
    final newlyUnlocked = <Achievement>[];

    _achievements = _achievements.map((achievement) {
      if (achievement.isUnlocked) return achievement;

      final shouldUnlock = switch (achievement.type) {
        AchievementType.firstHabit => _totalClaimedHabits >= 1,
        AchievementType.streak3 => _streak >= 3,
        AchievementType.streak7 => _streak >= 7,
        AchievementType.buy3Rewards => _totalPurchases >= 3,
        AchievementType.use5Rewards => _totalUses >= 5,
        AchievementType.water5 => _totalWaterClaims >= 5,
      };

      if (!shouldUnlock) return achievement;

      final unlocked = achievement.copyWith(
        isUnlocked: true,
        unlockedAt: DateTime.now(),
      );
      newlyUnlocked.add(unlocked);
      _addLog('Открыто достижение: ${achievement.title}');
      return unlocked;
    }).toList(growable: false);

    if (newlyUnlocked.isNotEmpty) {
      _pendingUnlockedAchievements = [
        ..._pendingUnlockedAchievements,
        ...newlyUnlocked,
      ];
    }
  }

  void _updateDailyQuestProgress(DailyQuestType type, int amount) {
    _dailyQuests = _dailyQuests.map((quest) {
      if (quest.type != type || quest.isClaimed) return quest;
      final nextProgress =
          (quest.progress + amount).clamp(0, quest.target) as int;
      return quest.copyWith(progress: nextProgress);
    }).toList(growable: false);
  }

  (int levelsGained, int newLevel) _applyRewards({
    required int xp,
    required int restMinutes,
  }) {
    _xp += xp;
    _restMinutes += restMinutes;

    var levelsGained = 0;
    while (_xp >= maxXp) {
      _xp -= maxXp;
      _level++;
      levelsGained++;
    }

    return (levelsGained, _level);
  }

  void _restoreTimerState() {
    _timer?.cancel();

    if (_activeTimerHabitId == null || _timerEndAt == null) return;

    final habitIndex = _habits.indexWhere((habit) => habit.id == _activeTimerHabitId);
    if (habitIndex == -1) {
      _clearTimerState();
      return;
    }

    final habit = _habits[habitIndex];
    if (habit.status != HabitStatus.inProgress) {
      _clearTimerState();
      return;
    }

    if (_timerEndAt!.isBefore(DateTime.now())) {
      _habits[habitIndex] = habit.copyWith(
        status: HabitStatus.rewardReady,
        proofSubmittedAt: DateTime.now(),
      );
      _clearTimerState();
      return;
    }

    _startTimerTicker();
  }

  void _startTimerTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_activeTimerHabitId == null || _timerEndAt == null) {
        timer.cancel();
        return;
      }

      final remaining = _timerEndAt!.difference(DateTime.now()).inSeconds;
      if (remaining <= 0) {
        timer.cancel();
        _finishActiveTimer();
        return;
      }

      notifyListeners();
    });
  }

  Future<void> _finishActiveTimer() async {
    if (_activeTimerHabitId == null) return;

    final index = _habits.indexWhere((habit) => habit.id == _activeTimerHabitId);
    if (index == -1) {
      _clearTimerState();
      await _saveAll();
      return;
    }

    final habit = _habits[index];
    _habits[index] = habit.copyWith(
      status: HabitStatus.rewardReady,
      proofSubmittedAt: DateTime.now(),
    );

    _clearTimerState();
    notifyListeners();
    await _saveAll();
  }

  void _clearTimerState() {
    _timer?.cancel();
    _timer = null;
    _activeTimerHabitId = null;
    _timerEndAt = null;
  }

  Future<bool> startTimerProof(String habitId) async {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return false;

    final habit = _habits[index];
    if (habit.isCompletedToday || habit.status != HabitStatus.idle) return false;
    if (habit.proofType != ProofType.timer || habit.targetSeconds <= 0) {
      return false;
    }
    if (_activeTimerHabitId != null) return false;

    _habits[index] = habit.copyWith(status: HabitStatus.inProgress);
    _activeTimerHabitId = habitId;
    _timerEndAt = DateTime.now().add(Duration(seconds: habit.targetSeconds));
    _startTimerTicker();

    notifyListeners();
    await _saveAll();
    return true;
  }

  Future<bool> submitNoteProof(String habitId, String note) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) return false;

    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return false;

    final habit = _habits[index];
    if (habit.isCompletedToday || habit.status != HabitStatus.idle) return false;
    if (habit.proofType != ProofType.note) return false;

    _habits[index] = habit.copyWith(
      status: HabitStatus.rewardReady,
      proofNote: trimmed,
      proofSubmittedAt: DateTime.now(),
    );

    notifyListeners();
    await _saveAll();
    return true;
  }

  void _updateStreakForToday(DateTime today) {
    if (_lastRewardDate == null) {
      _streak = 1;
      _lastRewardDate = today;
      return;
    }

    final difference = today.difference(_lastRewardDate!).inDays;
    if (difference == 0) return;
    if (difference == 1) {
      _streak += 1;
    } else {
      _streak = 1;
    }
    _lastRewardDate = today;
  }

  Future<RewardClaimResult> claimReward(String habitId) async {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return const RewardClaimResult(
        success: false,
        xpGained: 0,
        restMinutesGained: 0,
        levelsGained: 0,
        newLevel: 0,
      );
    }

    final habit = _habits[index];
    if (habit.status != HabitStatus.rewardReady) {
      return RewardClaimResult(
        success: false,
        xpGained: 0,
        restMinutesGained: 0,
        levelsGained: 0,
        newLevel: _level,
      );
    }

    final today = _today();
    _updateStreakForToday(today);

    final rewardState = _applyRewards(
      xp: habit.xpReward,
      restMinutes: habit.restMinutesReward,
    );

    _habits[index] = habit.copyWith(
      status: HabitStatus.completed,
      isCompletedToday: true,
    );

    _totalClaimedHabits += 1;
    if (habit.id == 'water') {
      _totalWaterClaims += 1;
    }

    _updateDailyQuestProgress(DailyQuestType.completeHabits, 1);
    _updateDailyQuestProgress(
      DailyQuestType.earnRestMinutes,
      habit.restMinutesReward,
    );

    _addLog(
      'Выполнено: ${habit.title}. Получено +${habit.restMinutesReward} мин. отдыха',
    );
    _checkAchievements();

    notifyListeners();
    await _saveAll();

    return RewardClaimResult(
      success: true,
      xpGained: habit.xpReward,
      restMinutesGained: habit.restMinutesReward,
      levelsGained: rewardState.$1,
      newLevel: rewardState.$2,
    );
  }

  Future<RewardClaimResult> claimDailyQuest(String questId) async {
    final index = _dailyQuests.indexWhere((quest) => quest.id == questId);
    if (index == -1) {
      return RewardClaimResult(
        success: false,
        xpGained: 0,
        restMinutesGained: 0,
        levelsGained: 0,
        newLevel: _level,
      );
    }

    final quest = _dailyQuests[index];
    if (!quest.isCompleted || quest.isClaimed) {
      return RewardClaimResult(
        success: false,
        xpGained: 0,
        restMinutesGained: 0,
        levelsGained: 0,
        newLevel: _level,
      );
    }

    final rewardState = _applyRewards(
      xp: quest.rewardXp,
      restMinutes: quest.rewardMinutes,
    );

    _dailyQuests[index] = quest.copyWith(isClaimed: true);
    _addLog(
      'Забран ежедневный квест: ${quest.title}. Получено +${quest.rewardMinutes} мин. отдыха',
    );
    _checkAchievements();

    notifyListeners();
    await _saveAll();

    return RewardClaimResult(
      success: true,
      xpGained: quest.rewardXp,
      restMinutesGained: quest.rewardMinutes,
      levelsGained: rewardState.$1,
      newLevel: rewardState.$2,
    );
  }

  Future<bool> buyItem(String itemId) async {
    final item = getShopItemById(itemId);
    if (item == null || _restMinutes < item.price) return false;

    _restMinutes -= item.price;
    _inventoryItemIds = [..._inventoryItemIds, item.id];
    _totalPurchases += 1;
    _updateDailyQuestProgress(DailyQuestType.buyReward, 1);
    _addLog('Куплено: ${item.title}. Списано -${item.price} мин.');
    _checkAchievements();

    notifyListeners();
    await _saveAll();
    return true;
  }

  Future<bool> useItem(String itemId) async {
    final itemIndex = _inventoryItemIds.indexOf(itemId);
    if (itemIndex == -1) return false;

    final item = getShopItemById(itemId);
    if (item == null) return false;

    final updatedInventory = List<String>.from(_inventoryItemIds)
      ..removeAt(itemIndex);
    _inventoryItemIds = updatedInventory;
    _totalUses += 1;
    _addLog('Активировано: ${item.title}');
    _checkAchievements();

    notifyListeners();
    await _saveAll();
    return true;
  }

  Future<void> resetProgress() async {
    _level = 1;
    _xp = 0;
    _restMinutes = 0;
    _streak = 0;
    _shopItems = _createDefaultShopItems();
    _dailyQuests = _createDefaultDailyQuests();
    _achievements = _createDefaultAchievements();
    _pendingUnlockedAchievements = [];
    _habits = _createDefaultHabits();
    _inventoryItemIds = [];
    _logs = [];
    _totalClaimedHabits = 0;
    _totalPurchases = 0;
    _totalUses = 0;
    _totalWaterClaims = 0;
    _lastOpenedDate = _today();
    _lastRewardDate = null;
    _clearTimerState();

    notifyListeners();
    await _saveAll();
  }

  Future<void> _saveStatsAndMeta() async {
    final prefs = await _getPrefs();

    await prefs.setInt(levelKey, _level);
    await prefs.setInt(xpKey, _xp);
    await prefs.setInt(restMinutesKey, _restMinutes);
    await prefs.remove(legacyGoldKey);
    await prefs.setInt(streakKey, _streak);
    await prefs.setInt(totalClaimedHabitsKey, _totalClaimedHabits);
    await prefs.setInt(totalPurchasesKey, _totalPurchases);
    await prefs.setInt(totalUsesKey, _totalUses);
    await prefs.setInt(totalWaterClaimsKey, _totalWaterClaims);

    if (_lastOpenedDate != null) {
      await prefs.setString(lastOpenedDateKey, _formatDate(_lastOpenedDate!));
    }

    if (_lastRewardDate != null) {
      await prefs.setString(lastRewardDateKey, _formatDate(_lastRewardDate!));
    } else {
      await prefs.remove(lastRewardDateKey);
      await prefs.remove(legacyLastCompletedDateKey);
    }

    if (_activeTimerHabitId != null && _timerEndAt != null) {
      await prefs.setString(activeTimerHabitIdKey, _activeTimerHabitId!);
      await prefs.setString(timerEndAtKey, _timerEndAt!.toIso8601String());
    } else {
      await prefs.remove(activeTimerHabitIdKey);
      await prefs.remove(timerEndAtKey);
    }
  }

  Future<void> _saveHabits() async {
    final prefs = await _getPrefs();
    final encoded = _habits
        .map((habit) => jsonEncode(habit.toMap()))
        .toList(growable: false);
    await prefs.setStringList(habitsStateKey, encoded);
  }

  Future<void> _saveDailyQuests() async {
    final prefs = await _getPrefs();
    final encoded = _dailyQuests
        .map((quest) => jsonEncode(quest.toMap()))
        .toList(growable: false);
    await prefs.setStringList(dailyQuestsStateKey, encoded);
  }

  Future<void> _saveInventory() async {
    final prefs = await _getPrefs();
    await prefs.setStringList(inventoryItemIdsKey, _inventoryItemIds);
  }

  Future<void> _saveLogs() async {
    final prefs = await _getPrefs();
    final encoded = _logs
        .map((log) => jsonEncode(log.toMap()))
        .toList(growable: false);
    await prefs.setStringList(gameLogsKey, encoded);
  }

  Future<void> _saveAchievements() async {
    final prefs = await _getPrefs();
    final encoded = _achievements
        .map((achievement) => jsonEncode(achievement.toMap()))
        .toList(growable: false);
    await prefs.setStringList(achievementsStateKey, encoded);
  }

  Future<void> _saveAll() async {
    await _saveStatsAndMeta();
    await _saveHabits();
    await _saveDailyQuests();
    await _saveInventory();
    await _saveLogs();
    await _saveAchievements();
  }
}
