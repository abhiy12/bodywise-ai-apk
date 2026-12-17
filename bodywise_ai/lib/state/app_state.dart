import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/food.dart';
import '../models/profile.dart';

class ChatMsg {
  final bool fromUser;
  final String text;
  const ChatMsg(this.fromUser, this.text);
}

class AppState extends ChangeNotifier {
  UserProfile? profile;
  List<MealEntry> meals = [];
  int waterMl = 0;
  final Set<int> doneExercises = {};
  final List<ChatMsg> chat = [];
  bool loaded = false;

  // DEMO DATA: no device is connected yet. These values are sample data only
  // and every screen that shows them labels them as such. Replace with
  // HealthKit / Health Connect readings when integrations are added.
  bool get usingDemoActivityData => true;
  int steps = 6240;
  int activeMinutes = 38;
  double sleepHours = 7.1;
  final List<int> weeklySteps = [5400, 7200, 8100, 6900, 9300, 4800, 6240];
  final List<int> weeklyCalories = [1850, 1720, 1900, 1650, 2010, 2200, 1480];
  final List<double> weeklySleep = [6.8, 7.2, 6.5, 7.4, 7.0, 8.1, 7.1];
  final List<int> weeklyWater = [1800, 2200, 2000, 1500, 2400, 2100, 1200];
  final List<double> weightTrend = [78.4, 78.2, 78.3, 77.9, 77.8, 77.6, 77.5];

  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final pj = p.getString('profile');
    if (pj != null) {
      try {
        profile = UserProfile.fromJson(jsonDecode(pj) as Map<String, dynamic>);
      } catch (_) {
        profile = null;
      }
    }
    if (p.getString('day') == _today()) {
      waterMl = p.getInt('water') ?? 0;
      final mj = p.getString('meals');
      if (mj != null) {
        try {
          meals = (jsonDecode(mj) as List)
              .map((e) => MealEntry.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {
          meals = [];
        }
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    if (profile != null) {
      await p.setString('profile', jsonEncode(profile!.toJson()));
    }
    await p.setString('day', _today());
    await p.setInt('water', waterMl);
    await p.setString('meals', jsonEncode(meals.map((m) => m.toJson()).toList()));
  }

  Future<void> saveProfile(UserProfile pr) async {
    profile = pr;
    notifyListeners();
    await _persist();
  }

  void addMeal(MealEntry m) {
    meals = [...meals, m];
    notifyListeners();
    _persist();
  }

  void removeMeal(int i) {
    meals = [...meals]..removeAt(i);
    notifyListeners();
    _persist();
  }

  void addWater(int ml) {
    waterMl = (waterMl + ml).clamp(0, 10000);
    notifyListeners();
    _persist();
  }

  void toggleExercise(int i) {
    if (!doneExercises.remove(i)) doneExercises.add(i);
    notifyListeners();
  }

  void addChat(ChatMsg m) {
    chat.add(m);
    notifyListeners();
  }

  /// Export everything the app stores as JSON text.
  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'profile': profile?.toJson(),
        'today': {
          'meals': meals.map((m) => m.toJson()).toList(),
          'waterMl': waterMl,
        },
        'note': 'Steps, sleep and weekly charts in the app are demo data.',
      });

  Future<void> deleteAllData() async {
    final p = await SharedPreferences.getInstance();
    await p.clear();
    profile = null;
    meals = [];
    waterMl = 0;
    doneExercises.clear();
    chat.clear();
    notifyListeners();
  }

  // ---- derived totals ----
  double get kcal => meals.fold(0.0, (a, m) => a + m.kcal);
  double get protein => meals.fold(0.0, (a, m) => a + m.protein);
  double get carbs => meals.fold(0.0, (a, m) => a + m.carbs);
  double get fat => meals.fold(0.0, (a, m) => a + m.fat);
  double get fibre => meals.fold(0.0, (a, m) => a + m.fibre);

  double get distanceKm => steps * 0.00076;
  int get activeCalories => (steps * 0.04).round();

  List<Exercise> get todaysWorkout {
    final pr = profile;
    final level = pr?.experience ?? 'Beginner';
    final reps = level == 'Beginner' ? 8 : (level == 'Intermediate' ? 12 : 15);
    final sets = level == 'Advanced' ? 4 : 3;
    return [
      const Exercise('Warm-up: march on the spot', '3 min', 'Easy pace, swing the arms'),
      Exercise('Bodyweight squats', '$sets x $reps', 'Rest 45 s between sets. Keep heels down'),
      Exercise('Wall or knee push-ups', '$sets x $reps', 'Rest 45 s. Stop if shoulders hurt'),
      Exercise('Glute bridge', '$sets x $reps', 'Rest 45 s. Squeeze at the top'),
      const Exercise('Plank', '3 x 20 s', 'Rest 30 s. Keep a straight line'),
      const Exercise('Cool-down stretch', '5 min', 'Hamstrings, chest, hips. Breathe slowly'),
    ];
  }

  /// "What Should I Do Next?" - simple rules based on today's data.
  String nextAction() {
    final pr = profile;
    if (pr == null) return 'Finish your profile to get a personal plan.';
    final hour = DateTime.now().hour;
    final waterT = pr.waterTargetMl;
    if (meals.isEmpty && hour >= 6 && hour < 11) {
      return 'Log your breakfast. A protein-rich start (curd, eggs, moong chilla) keeps you full longer.';
    }
    if (waterT != null && hour >= 11 && waterMl < waterT * (hour / 22)) {
      return 'You are behind on water. Have a glass (250 ml) now.';
    }
    if (steps < pr.stepGoal * 0.5 && hour >= 15) {
      return 'A 15 minute walk would bring you closer to your ${pr.stepGoal} step goal.';
    }
    if (protein < pr.proteinTarget * 0.5 && hour >= 14 && meals.isNotEmpty) {
      return 'Protein is a bit low. Dal, paneer, curd, eggs or roasted chana for your next meal or snack.';
    }
    if (doneExercises.length < todaysWorkout.length && hour >= 16) {
      return 'Your workout is waiting. About 25 minutes, gentle pace.';
    }
    if (hour >= 21) {
      return 'Start winding down. Dim lights and put the phone away before ${pr.bedtime}.';
    }
    return 'You are on track. Take a short stretch break and sip some water.';
  }
}

class Exercise {
  final String name, amount, tip;
  const Exercise(this.name, this.amount, this.tip);
}
