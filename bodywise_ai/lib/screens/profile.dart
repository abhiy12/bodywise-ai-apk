import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  final AppState state;
  const ProfileScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & privacy'), backgroundColor: BW.bg),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        BCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('${p.age} y, ${p.heightCm.round()} cm, ${p.weightKg} kg'),
            Text('Goal: ${p.goal}'),
            Text('Diet: ${p.diet}, ${p.cuisine} cuisine'),
            Text('BMI ${p.bmi.toStringAsFixed(1)} (${p.bmiLabel})'),
            if (p.hasMedicalFlags)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Disclaimer('You listed medical notes. Please check meal, exercise and hydration plans with your doctor.'),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.copy),
          label: const Text('Export my data (copy as JSON)'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: state.exportJson()));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
            }
          },
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Redo onboarding'),
          onPressed: () async {
            await state.deleteAllData();
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: BW.rose),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete all my data'),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Delete all data?'),
                content: const Text('This removes your profile and logs from this device. It cannot be undone.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                ],
              ),
            );
            if (ok == true) {
              await state.deleteAllData();
              if (context.mounted) Navigator.of(context).pop();
            }
          },
        ),
        const SizedBox(height: 20),
        const Disclaimer('Your data is stored on this device only in this version. If you feel unwell or have an emergency, contact local emergency services (112 in India).'),
      ]),
    );
  }
}
