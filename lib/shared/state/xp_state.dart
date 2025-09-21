import 'package:flutter/foundation.dart';

class XpState extends ChangeNotifier {
  int xp = 0;
  int streakDays = 0;
  DateTime? lastCheckInDate;

  void awardDailyGoal() => _addXp(10);
  void awardOptionalTask() => _addXp(5);
  void awardDailyCheckIn() => _addXp(3);
  void awardWeeklyReflection() => _addXp(20);
  void awardStreakBonus() => _addXp(30);

  void recordCheckIn(DateTime date) {
    if (lastCheckInDate == null || !_isSameDay(lastCheckInDate!, date)) {
      if (lastCheckInDate != null && _isYesterday(lastCheckInDate!, date)) {
        streakDays += 1;
      } else {
        streakDays = 1;
      }
      lastCheckInDate = date;
      if (streakDays > 0 && streakDays % 7 == 0) {
        awardStreakBonus();
      }
      notifyListeners();
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isYesterday(DateTime prev, DateTime now) {
    final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    return _isSameDay(prev, yesterday);
  }

  void _addXp(int amount) {
    xp += amount;
    notifyListeners();
  }
}


