import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import '../models/food.dart';
import '../state/app_state.dart';

/// Configure at build time:
///   flutter run --dart-define=AI_PROXY_URL=https://your-backend/ai
///
/// Do NOT ship a raw model API key inside a mobile app. Point AI_PROXY_URL at
/// your own backend, which holds the key, applies rate limits, and forwards to
/// the model. With no URL configured, the app uses local rule-based replies
/// and a clearly labelled mock food estimate.
class AiConfig {
  static const proxyUrl = String.fromEnvironment('AI_PROXY_URL');
  static bool get live => proxyUrl.isNotEmpty;
}

const coachSystemPrompt = '''
You are BODYWISE AI Coach, a friendly wellness coach. Give practical, personalised
answers using the supplied profile and today's data. You give general wellness
guidance only: do not diagnose conditions, do not recommend or change medication,
and never suggest extreme diets or exercise. For medical conditions, injuries,
medication questions, or concerning readings, advise seeing a doctor. If someone
describes chest pain, trouble breathing, fainting or another emergency, tell them
to contact local emergency services immediately. Prefer Indian food examples when
the profile prefers Indian cuisine.''';

class FoodGuess {
  final String name;
  final double kcal, protein, carbs, fat, fibre;
  final bool isMock;
  const FoodGuess(this.name, this.kcal, this.protein, this.carbs, this.fat,
      this.fibre, this.isMock);
}

class AiService {
  String contextFor(AppState s) {
    final p = s.profile;
    if (p == null) return 'No profile yet.';
    return 'Profile: ${p.name}, ${p.age}y, ${p.gender}, ${p.heightCm.round()} cm, '
        '${p.weightKg} kg, goal: ${p.goal}, diet: ${p.diet}, cuisine: ${p.cuisine}, '
        'allergies: ${p.allergies.isEmpty ? "none" : p.allergies}, '
        'medical notes: ${p.conditions.isEmpty ? "none" : p.conditions}. '
        'Targets: ${p.calorieTarget} kcal, ${p.proteinTarget} g protein, '
        '${p.stepGoal} steps. Today so far: ${s.kcal.round()} kcal, '
        '${s.protein.round()} g protein, ${s.waterMl} ml water, '
        '${s.steps} steps (demo data), sleep ${s.sleepHours} h (demo data).';
  }

  Future<String> chat(AppState s, String question) async {
    if (AiConfig.live) {
      try {
        final history = s.chat
            .map((m) => {'role': m.fromUser ? 'user' : 'assistant', 'content': m.text})
            .toList();
        final res = await http
            .post(
              Uri.parse(AiConfig.proxyUrl),
              headers: {'content-type': 'application/json'},
              body: jsonEncode({
                'system': '$coachSystemPrompt\n\n${contextFor(s)}',
                'messages': history,
              }),
            )
            .timeout(const Duration(seconds: 30));
        if (res.statusCode == 200) {
          final j = jsonDecode(res.body) as Map<String, dynamic>;
          final t = j['reply'] as String?;
          if (t != null && t.isNotEmpty) return t;
        }
      } catch (_) {
        // fall through to local reply
      }
    }
    return _localReply(s, question);
  }

  String _localReply(AppState s, String q) {
    final p = s.profile;
    final t = q.toLowerCase();
    final emergency = RegExp(r'chest pain|can.?t breathe|faint|suicid|stroke');
    if (emergency.hasMatch(t)) {
      return 'This could be serious. Please contact local emergency services '
          'right now (112 in India) or go to the nearest hospital.';
    }
    if (p == null) return 'Complete your profile first and I can personalise answers.';
    if (t.contains('step')) {
      return 'You have ${s.steps} steps today (demo data) against a goal of ${p.stepGoal}.';
    }
    if (t.contains('protein')) {
      final left = (p.proteinTarget - s.protein).round();
      return left > 0
          ? 'You have had ${s.protein.round()} g of ${p.proteinTarget} g protein. About $left g to go: dal, paneer, curd, eggs or roasted chana can help.'
          : 'You have reached your protein target today. Nicely done.';
    }
    if (t.contains('calorie')) {
      return 'You have logged ${s.kcal.round()} kcal of about ${p.calorieTarget} kcal. These are estimates, not exact figures.';
    }
    if (t.contains('breakfast')) {
      return p.diet == 'Non-vegetarian'
          ? 'Try 2 egg bhurji with 1 roti and a fruit. Roughly 350 kcal and 18 g protein.'
          : 'Try 2 moong dal chillas with curd. Roughly 270 kcal and 17 g protein.';
    }
    if (t.contains('dinner')) {
      return p.diet == 'Non-vegetarian'
          ? 'Grilled fish or chicken with sabzi, 1 roti and a small bowl of dal. Keep it light, 2 to 3 hours before bed.'
          : 'Vegetable khichdi with curd, or dal, sabzi and 1 to 2 rotis. Keep it light, 2 to 3 hours before bed.';
    }
    if (t.contains('sleep')) {
      return 'Aim for ${p.sleepTargetHours} hours. Keep a fixed bedtime (${p.bedtime}), avoid caffeine after afternoon, and dim screens an hour before bed. If sleep trouble persists, speak to a doctor.';
    }
    if (t.contains('exercise') || t.contains('workout')) {
      return 'Today: a gentle ${p.experience.toLowerCase()} strength circuit plus your walk. Open the Activity tab for the exercises.';
    }
    return 'I can help with meals, steps, protein, sleep and workouts. Connect the AI service for open-ended answers. I give wellness guidance only, not medical advice.';
  }

  /// Photo estimate. Real recognition needs a vision backend behind AI_PROXY_URL
  /// (path /food). Until then returns a clearly labelled mock guess.
  Future<FoodGuess> recognizeFood(Uint8List bytes) async {
    if (AiConfig.live) {
      try {
        final res = await http
            .post(
              Uri.parse('${AiConfig.proxyUrl}/food'),
              headers: {'content-type': 'application/json'},
              body: jsonEncode({'imageBase64': base64Encode(bytes)}),
            )
            .timeout(const Duration(seconds: 40));
        if (res.statusCode == 200) {
          final j = jsonDecode(res.body) as Map<String, dynamic>;
          return FoodGuess(
            j['name'] as String? ?? 'Unknown food',
            (j['kcal'] as num?)?.toDouble() ?? 0,
            (j['protein'] as num?)?.toDouble() ?? 0,
            (j['carbs'] as num?)?.toDouble() ?? 0,
            (j['fat'] as num?)?.toDouble() ?? 0,
            (j['fibre'] as num?)?.toDouble() ?? 0,
            false,
          );
        }
      } catch (_) {}
    }
    final f = indianFoods.firstWhere((e) => e.name.startsWith('Dal tadka'));
    return FoodGuess('Dal tadka (sample guess)', f.kcal, f.protein, f.carbs,
        f.fat, f.fibre, true);
  }
}
