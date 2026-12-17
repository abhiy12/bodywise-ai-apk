import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ActivityScreen extends StatelessWidget {
  final AppState state;
  const ActivityScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    final w = state.todaysWorkout;
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: Text('Activity', style: Theme.of(context).textTheme.headlineSmall)),
          const DemoBadge(),
        ]),
        const SizedBox(height: 14),
        BCard(
          child: Row(children: [
            Ring(value: state.steps / p.stepGoal, color: BW.green, center: '${state.steps}', label: 'of ${p.stepGoal} steps', size: 110),
            const SizedBox(width: 20),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _line('Distance', '${state.distanceKm.toStringAsFixed(1)} km'),
                _line('Active time', '${state.activeMinutes} min'),
                _line('Active burn (est.)', '${state.activeCalories} kcal'),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        const Disclaimer('Connect Apple Health or Health Connect to replace this sample data with your real steps. Not connected yet.'),
        const SectionTitle('Today\'s workout'),
        for (var i = 0; i < w.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: CheckboxListTile(
                value: state.doneExercises.contains(i),
                activeColor: BW.green,
                onChanged: (_) => state.toggleExercise(i),
                title: Text(w[i].name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${w[i].amount} · ${w[i].tip}'),
              ),
            ),
          ),
        const SizedBox(height: 8),
        const Disclaimer('Move at a comfortable pace. Stop if you feel pain, dizziness or chest discomfort, and seek medical help. Take 1 to 2 rest days a week.'),
        const SectionTitle('Stretch breaks'),
        BCard(
          child: Text('Every 60 to 90 minutes of sitting: stand, roll your shoulders, stretch your hamstrings and walk for 2 minutes.',
              style: Theme.of(context).textTheme.bodyMedium),
        ),
      ]),
    );
  }

  Widget _line(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(a, style: const TextStyle(color: BW.muted, fontSize: 13))),
          Text(b, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );
}
