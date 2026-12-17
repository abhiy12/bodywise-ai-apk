import 'dart:math' as math;

class UserProfile {
  String name;
  int age;
  String gender; // Female, Male, Other
  double heightCm;
  double weightKg;
  String goal; // Lose weight, Maintain, Build muscle, Improve fitness
  double? targetWeightKg;
  String diet; // Vegetarian, Vegan, Non-vegetarian
  String cuisine; // Indian, International, Both
  String allergies;
  String conditions;
  String medications;
  bool fluidRestricted;
  String activityLevel; // Sedentary, Light, Moderate, Active
  String experience; // Beginner, Intermediate, Advanced
  String bedtime; // HH:mm
  String wakeTime; // HH:mm

  UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    this.goal = 'Improve fitness',
    this.targetWeightKg,
    this.diet = 'Vegetarian',
    this.cuisine = 'Indian',
    this.allergies = '',
    this.conditions = '',
    this.medications = '',
    this.fluidRestricted = false,
    this.activityLevel = 'Light',
    this.experience = 'Beginner',
    this.bedtime = '22:30',
    this.wakeTime = '06:30',
  });

  bool get isMinor => age < 18;
  bool get hasMedicalFlags =>
      conditions.trim().isNotEmpty || medications.trim().isNotEmpty;

  double get bmi => weightKg / math.pow(heightCm / 100, 2);

  String get bmiLabel {
    final b = bmi;
    if (b < 18.5) return 'Below typical range';
    if (b < 25) return 'Typical range';
    if (b < 30) return 'Above typical range';
    return 'Well above typical range';
  }

  /// Mifflin-St Jeor estimate.
  double get bmr {
    final s = gender == 'Male' ? 5 : (gender == 'Female' ? -161 : -78);
    return 10 * weightKg + 6.25 * heightCm - 5 * age + s;
  }

  double get activityFactor {
    switch (activityLevel) {
      case 'Sedentary':
        return 1.2;
      case 'Moderate':
        return 1.55;
      case 'Active':
        return 1.725;
      default:
        return 1.375;
    }
  }

  double get tdee => bmr * activityFactor;

  /// Gentle targets only: modest deficit/surplus, with a safety floor.
  int get calorieTarget {
    var t = tdee;
    if (!isMinor) {
      if (goal == 'Lose weight') t -= 400;
      if (goal == 'Build muscle') t += 300;
    }
    final floor = gender == 'Male' ? 1500.0 : 1200.0;
    return math.max(t, floor).round();
  }

  int get proteinTarget {
    final perKg = goal == 'Build muscle' ? 1.6 : 1.2;
    return (weightKg * perKg).round();
  }

  int get fatTarget => ((calorieTarget * 0.27) / 9).round();

  int get carbTarget =>
      ((calorieTarget - proteinTarget * 4 - fatTarget * 9) / 4).round();

  int get fibreTarget => 30;

  /// null when the user has a medical fluid restriction.
  int? get waterTargetMl {
    if (fluidRestricted) return null;
    return ((weightKg * 35) / 250).round() * 250;
  }

  int get stepGoal {
    switch (activityLevel) {
      case 'Sedentary':
        return 6000;
      case 'Moderate':
        return 9000;
      case 'Active':
        return 10000;
      default:
        return 7500;
    }
  }

  double get sleepTargetHours => isMinor ? 9 : 7.5;

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gender': gender,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'goal': goal,
        'targetWeightKg': targetWeightKg,
        'diet': diet,
        'cuisine': cuisine,
        'allergies': allergies,
        'conditions': conditions,
        'medications': medications,
        'fluidRestricted': fluidRestricted,
        'activityLevel': activityLevel,
        'experience': experience,
        'bedtime': bedtime,
        'wakeTime': wakeTime,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] as String? ?? '',
        age: (j['age'] as num?)?.toInt() ?? 30,
        gender: j['gender'] as String? ?? 'Other',
        heightCm: (j['heightCm'] as num?)?.toDouble() ?? 170,
        weightKg: (j['weightKg'] as num?)?.toDouble() ?? 70,
        goal: j['goal'] as String? ?? 'Improve fitness',
        targetWeightKg: (j['targetWeightKg'] as num?)?.toDouble(),
        diet: j['diet'] as String? ?? 'Vegetarian',
        cuisine: j['cuisine'] as String? ?? 'Indian',
        allergies: j['allergies'] as String? ?? '',
        conditions: j['conditions'] as String? ?? '',
        medications: j['medications'] as String? ?? '',
        fluidRestricted: j['fluidRestricted'] as bool? ?? false,
        activityLevel: j['activityLevel'] as String? ?? 'Light',
        experience: j['experience'] as String? ?? 'Beginner',
        bedtime: j['bedtime'] as String? ?? '22:30',
        wakeTime: j['wakeTime'] as String? ?? '06:30',
      );
}
