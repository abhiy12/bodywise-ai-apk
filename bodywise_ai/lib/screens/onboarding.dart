import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class OnboardingScreen extends StatefulWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = 6;
  int step = 0;
  String? error;

  final name = TextEditingController();
  final age = TextEditingController();
  final height = TextEditingController();
  final weight = TextEditingController();
  final target = TextEditingController();
  final allergies = TextEditingController();
  final conditions = TextEditingController();
  final meds = TextEditingController();

  String gender = 'Female';
  String goal = 'Improve fitness';
  String diet = 'Vegetarian';
  String cuisine = 'Indian';
  String activity = 'Light';
  String experience = 'Beginner';
  bool fluidRestricted = false;
  TimeOfDay bed = const TimeOfDay(hour: 22, minute: 30);
  TimeOfDay wake = const TimeOfDay(hour: 6, minute: 30);

  @override
  void dispose() {
    for (final c in [name, age, height, weight, target, allergies, conditions, meds]) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  UserProfile _build() => UserProfile(
        name: name.text.trim(),
        age: int.parse(age.text.trim()),
        gender: gender,
        heightCm: double.parse(height.text.trim()),
        weightKg: double.parse(weight.text.trim()),
        goal: goal,
        targetWeightKg: double.tryParse(target.text.trim()),
        diet: diet,
        cuisine: cuisine,
        allergies: allergies.text.trim(),
        conditions: conditions.text.trim(),
        medications: meds.text.trim(),
        fluidRestricted: fluidRestricted,
        activityLevel: activity,
        experience: experience,
        bedtime: _fmt(bed),
        wakeTime: _fmt(wake),
      );

  bool _validateBasics() {
    final a = int.tryParse(age.text.trim());
    final h = double.tryParse(height.text.trim());
    final w = double.tryParse(weight.text.trim());
    if (name.text.trim().isEmpty) return _err('Please enter your name.');
    if (a == null || a < 13 || a > 100) return _err('Enter an age between 13 and 100.');
    if (h == null || h < 100 || h > 230) return _err('Enter height in cm (100 to 230).');
    if (w == null || w < 25 || w > 300) return _err('Enter weight in kg (25 to 300).');
    return true;
  }

  bool _err(String m) {
    setState(() => error = m);
    return false;
  }

  void _next() {
    setState(() => error = null);
    if (step == 0 && !_validateBasics()) return;
    if (step == _steps - 1) {
      widget.state.saveProfile(_build());
      return;
    }
    setState(() => step++);
  }

  Widget _chips(List<String> options, String value, ValueChanged<String> on) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options
          .map((o) => ChoiceChip(
                label: Text(o),
                selected: value == o,
                selectedColor: tint(BW.green, 0.25),
                onSelected: (_) => setState(() => on(o)),
              ))
          .toList(),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(t, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _text(TextEditingController c, String label,
      {String? suffix, bool number = false, String? hint, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: c,
        maxLines: lines,
        keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        decoration: fieldDecoration(label, suffix: suffix, hint: hint),
      ),
    );
  }

  Future<void> _pickTime(bool isBed) async {
    final t = await showTimePicker(context: context, initialTime: isBed ? bed : wake);
    if (t != null) setState(() => isBed ? bed = t : wake = t);
  }

  List<Widget> _stepBody() {
    switch (step) {
      case 0:
        return [
          const Text('Let us start with the basics', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Used for calorie and hydration estimates.', style: Theme.of(context).textTheme.bodySmall),
          _text(name, 'Full name'),
          _text(age, 'Age', number: true, suffix: 'years'),
          _label('Gender (used for energy calculations)'),
          _chips(['Female', 'Male', 'Other'], gender, (v) => gender = v),
          _text(height, 'Height', number: true, suffix: 'cm'),
          _text(weight, 'Current weight', number: true, suffix: 'kg'),
        ];
      case 1:
        return [
          const Text('What is your goal?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          _label('Main goal'),
          _chips(['Lose weight', 'Maintain', 'Build muscle', 'Improve fitness'], goal, (v) => goal = v),
          if (goal == 'Lose weight' || goal == 'Build muscle') _text(target, 'Target weight (optional)', number: true, suffix: 'kg'),
          const SizedBox(height: 16),
          const Disclaimer('Plans use a gentle pace only. No crash diets or extreme targets.'),
        ];
      case 2:
        return [
          const Text('Food preferences', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          _label('Diet'),
          _chips(['Vegetarian', 'Vegan', 'Non-vegetarian'], diet, (v) => diet = v),
          _label('Cuisine'),
          _chips(['Indian', 'International', 'Both'], cuisine, (v) => cuisine = v),
          _text(allergies, 'Food allergies / restrictions (optional)', hint: 'e.g. peanuts, lactose', lines: 2),
        ];
      case 3:
        return [
          const Text('Health notes (optional)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Disclaimer('BODYWISE gives general wellness guidance, not medical advice. Please follow your doctor for any condition.'),
          _text(conditions, 'Medical conditions or injuries', lines: 2),
          _text(meds, 'Current medications', lines: 2),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('My doctor has limited my fluid intake'),
            value: fluidRestricted,
            activeColor: BW.green,
            onChanged: (v) => setState(() => fluidRestricted = v),
          ),
        ];
      case 4:
        return [
          const Text('Your routine', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          _label('Daily activity level'),
          _chips(['Sedentary', 'Light', 'Moderate', 'Active'], activity, (v) => activity = v),
          _label('Exercise experience'),
          _chips(['Beginner', 'Intermediate', 'Advanced'], experience, (v) => experience = v),
          _label('Sleep schedule'),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => _pickTime(true), icon: const Icon(Icons.bedtime_outlined), label: Text('Bed ${_fmt(bed)}'))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(onPressed: () => _pickTime(false), icon: const Icon(Icons.wb_sunny_outlined), label: Text('Wake ${_fmt(wake)}'))),
          ]),
        ];
      default:
        final p = _build();
        return [
          const Text('Your health profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          BCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _row('BMI', '${p.bmi.toStringAsFixed(1)} (${p.bmiLabel})'),
              _row('Daily energy (est.)', '${p.tdee.round()} kcal'),
              _row('Calorie target', '${p.calorieTarget} kcal'),
              _row('Protein', '${p.proteinTarget} g'),
              _row('Water', p.waterTargetMl == null ? 'Follow your doctor\'s advice' : '${p.waterTargetMl} ml'),
              _row('Step goal', '${p.stepGoal}'),
              _row('Sleep', '${p.sleepTargetHours} h'),
            ]),
          ),
          const SizedBox(height: 12),
          const Disclaimer('All figures are estimates. BMI does not tell the whole story. A doctor or dietitian can personalise further.'),
          if (p.isMinor) ...[
            const SizedBox(height: 8),
            const Disclaimer('Under 18: weight-loss targets are not applied. Please involve a parent or doctor.'),
          ],
        ];
    }
  }

  Widget _row(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(a, style: Theme.of(context).textTheme.bodySmall)),
          Flexible(child: Text(b, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final skippable = step >= 1 && step < _steps - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              if (step > 0)
                IconButton(onPressed: () => setState(() => step--), icon: const Icon(Icons.arrow_back)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: (step + 1) / _steps, minHeight: 6, color: BW.green, backgroundColor: BW.soft),
                ),
              ),
              if (skippable) TextButton(onPressed: _next, child: const Text('Skip')),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (step == 0) ...[
                  const Text('BODYWISE AI', style: TextStyle(fontSize: 14, letterSpacing: 2, fontWeight: FontWeight.w800, color: BW.green)),
                  const Text('Your Entire Health. One Intelligent App.', style: TextStyle(fontSize: 13, color: BW.muted)),
                  const SizedBox(height: 20),
                ],
                ..._stepBody(),
                if (error != null)
                  Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: BW.rose))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: BW.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: _next,
                child: Text(step == _steps - 1 ? 'Start my plan' : 'Continue'),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
