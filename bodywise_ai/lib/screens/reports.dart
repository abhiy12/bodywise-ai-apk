import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ReportsScreen extends StatelessWidget {
  final AppState state;
  const ReportsScreen({super.key, required this.state});

  double _avg(List<num> v) => v.isEmpty ? 0 : v.fold<double>(0, (a, b) => a + b) / v.length;

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final totalSteps = state.weeklySteps.fold<int>(0, (a, b) => a + b);
    final avgSteps = _avg(state.weeklySteps);
    final avgSleep = _avg(state.weeklySleep);
    final w0 = state.weightTrend.first, w1 = state.weightTrend.last;
    final hitDays = state.weeklySteps.where((s) => s >= p.stepGoal).length;
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: Text('Weekly report', style: Theme.of(context).textTheme.headlineSmall)),
          const DemoBadge(),
        ]),
        const SizedBox(height: 4),
        Text('Sample week shown. Reports fill with your real data as you log.', style: Theme.of(context).textTheme.bodySmall),
        const SectionTitle('Steps'),
        BCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BarChart(values: state.weeklySteps.map((e) => e.toDouble()).toList(), labels: days, color: BW.green, goal: p.stepGoal.toDouble()),
          const SizedBox(height: 10),
          Text('Total $totalSteps · average ${avgSteps.round()} per day · goal met $hitDays of 7 days'),
        ])),
        const SectionTitle('Calories eaten'),
        BCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BarChart(values: state.weeklyCalories.map((e) => e.toDouble()).toList(), labels: days, color: BW.amber),
          const SizedBox(height: 10),
          Text('Average ${_avg(state.weeklyCalories).round()} kcal · target ${p.calorieTarget} kcal'),
        ])),
        const SectionTitle('Sleep'),
        BCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BarChart(values: state.weeklySleep, labels: days, color: BW.violet, goal: p.sleepTargetHours),
          const SizedBox(height: 10),
          Text('Average ${avgSleep.toStringAsFixed(1)} h · target ${p.sleepTargetHours} h'),
        ])),
        const SectionTitle('Weight trend'),
        BCard(child: Text(
          '${w0.toStringAsFixed(1)} kg to ${w1.toStringAsFixed(1)} kg over the week (${(w1 - w0).toStringAsFixed(1)} kg). '
          'Day to day weight moves with water and food, so look at the trend over several weeks rather than single days.',
        )),
        const SectionTitle('Suggestions'),
        BCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(avgSteps < p.stepGoal
              ? '• Add a 10 minute walk after lunch or dinner to lift your average steps.'
              : '• Your step average is above goal. Keep it steady.'),
          const SizedBox(height: 6),
          Text(avgSleep < p.sleepTargetHours
              ? '• Try a consistent bedtime of ${p.bedtime} to raise sleep time.'
              : '• Sleep is on target. Nice consistency.'),
          const SizedBox(height: 6),
          const Text('• Aim for protein at each meal to stay full.'),
        ])),
        const SizedBox(height: 16),
        const Disclaimer('Reports are general wellness summaries, not medical assessments.'),
      ]),
    );
  }
}
