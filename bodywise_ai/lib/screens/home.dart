import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'profile.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    final waterT = p.waterTargetMl;
    final hour = DateTime.now().hour;
    final greet = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$greet,', style: Theme.of(context).textTheme.bodySmall),
              Text(p.name, style: Theme.of(context).textTheme.headlineSmall),
            ]),
          ),
          IconButton.filledTonal(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileScreen(state: state))),
            icon: const Icon(Icons.person_outline),
          ),
        ]),
        const SizedBox(height: 16),
        BCard(
          color: BW.deep,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              const Text('What Should I Do Next?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
            ]),
            const SizedBox(height: 10),
            Text(state.nextAction(), style: const TextStyle(color: Colors.white, height: 1.4)),
          ]),
        ),
        const SectionTitle('Today'),
        BCard(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Ring(value: state.kcal / p.calorieTarget, color: BW.amber, center: '${state.kcal.round()}', label: 'of ${p.calorieTarget} kcal'),
            Ring(value: state.steps / p.stepGoal, color: BW.green, center: '${state.steps}', label: 'of ${p.stepGoal} steps'),
            Ring(
              value: waterT == null ? 0 : state.waterMl / waterT,
              color: BW.blue,
              center: '${state.waterMl}',
              label: waterT == null ? 'ml (no target)' : 'of $waterT ml',
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          const DemoBadge(text: 'STEPS, SLEEP & ACTIVITY ARE DEMO DATA'),
        ]),
        const SectionTitle('Water'),
        BCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (waterT == null)
              const Text('You told us your doctor limits your fluids. Log intake if you like, but follow your doctor\'s advice for amounts.'),
            const SizedBox(height: 4),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final ml in [100, 250, 500])
                ActionChip(
                  avatar: const Icon(Icons.water_drop_outlined, size: 16, color: BW.blue),
                  label: Text('+$ml ml'),
                  onPressed: () => state.addWater(ml),
                ),
              ActionChip(label: const Text('Undo 250'), onPressed: () => state.addWater(-250)),
            ]),
          ]),
        ),
        const SectionTitle('Nutrition'),
        BCard(
          child: Column(children: [
            MacroBar(label: 'Protein', value: state.protein, target: p.proteinTarget.toDouble(), color: BW.rose),
            MacroBar(label: 'Carbohydrates', value: state.carbs, target: p.carbTarget.toDouble(), color: BW.amber),
            MacroBar(label: 'Fat', value: state.fat, target: p.fatTarget.toDouble(), color: BW.violet),
            MacroBar(label: 'Fibre', value: state.fibre, target: p.fibreTarget.toDouble(), color: BW.green),
          ]),
        ),
        const SectionTitle('Activity & recovery'),
        Row(children: [
          Expanded(child: _tile(context, Icons.timer_outlined, '${state.activeMinutes} min', 'Active time', BW.green)),
          const SizedBox(width: 12),
          Expanded(child: _tile(context, Icons.local_fire_department_outlined, '${state.activeCalories} kcal', 'Active burn (est.)', BW.rose)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _tile(context, Icons.bedtime_outlined, '${state.sleepHours} h', 'Sleep last night', BW.violet)),
          const SizedBox(width: 12),
          Expanded(child: _tile(context, Icons.bolt_outlined, '${p.tdee.round()} kcal', 'Daily energy (est.)', BW.amber)),
        ]),
        const SizedBox(height: 12),
        BCard(
          child: Row(children: [
            const Icon(Icons.fitness_center, color: BW.green),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Workout: ${state.doneExercises.length} of ${state.todaysWorkout.length} done', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        const Disclaimer('Calorie and energy figures are estimates. For medical concerns, speak to a doctor.'),
      ]),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String value, String label, Color c) {
    return BCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: c),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
