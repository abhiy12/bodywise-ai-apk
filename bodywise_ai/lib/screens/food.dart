import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/food.dart';
import '../services/ai_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class FoodScreen extends StatelessWidget {
  final AppState state;
  final AiService ai;
  const FoodScreen({super.key, required this.state, required this.ai});

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    final remaining = p.calorieTarget - state.kcal.round();
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Text('Food', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 14),
        BCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: _stat('Eaten', '${state.kcal.round()} kcal')),
              Expanded(child: _stat('Target', '${p.calorieTarget} kcal')),
              Expanded(child: _stat(remaining >= 0 ? 'Left' : 'Over', '${remaining.abs()} kcal')),
            ]),
            const SizedBox(height: 8),
            MacroBar(label: 'Protein', value: state.protein, target: p.proteinTarget.toDouble(), color: BW.rose),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: BW.green, minimumSize: const Size.fromHeight(48)),
              icon: const Icon(Icons.search),
              label: const Text('Search food'),
              onPressed: () => _search(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Scan meal'),
              onPressed: () => _photo(context),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        const Disclaimer('Photo and portion estimates are approximate. Please check and correct them. Barcode scanning is not available yet.'),
        for (final slot in mealSlots) ..._slot(context, slot),
        const SizedBox(height: 16),
        const Disclaimer('This is general wellness guidance, not a therapeutic diet. If you have a medical condition, follow your doctor or dietitian.'),
      ]),
    );
  }

  Widget _stat(String l, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l, style: const TextStyle(color: BW.muted, fontSize: 12)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ]);

  List<Widget> _slot(BuildContext context, String slot) {
    final idx = <int>[];
    for (var i = 0; i < state.meals.length; i++) {
      if (state.meals[i].slot == slot) idx.add(i);
    }
    return [
      SectionTitle(slot),
      if (idx.isEmpty)
        BCard(child: Text('Nothing logged', style: Theme.of(context).textTheme.bodySmall))
      else
        BCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(children: [
            for (final i in idx)
              ListTile(
                title: Text(state.meals[i].name),
                subtitle: Text(
                  '${state.meals[i].kcal.round()} kcal · P ${state.meals[i].protein.round()} g${state.meals[i].estimated ? " · estimate" : ""}',
                ),
                trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => state.removeMeal(i)),
              ),
          ]),
        ),
    ];
  }

  String _guessSlot() {
    final h = DateTime.now().hour;
    if (h < 10) return 'Breakfast';
    if (h < 12) return 'Mid-morning';
    if (h < 15) return 'Lunch';
    if (h < 18) return 'Evening snack';
    return 'Dinner';
  }

  Future<void> _search(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BW.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => _SearchSheet(state: state, defaultSlot: _guessSlot()),
    );
  }

  Future<void> _photo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_camera), title: const Text('Take photo'), onTap: () => Navigator.pop(c, ImageSource.camera)),
          ListTile(leading: const Icon(Icons.photo_library), title: const Text('Choose from gallery'), onTap: () => Navigator.pop(c, ImageSource.gallery)),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1280, imageQuality: 80);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final guess = await ai.recognizeFood(bytes);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => _GuessDialog(state: state, guess: guess, slot: _guessSlot()),
      );
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not read the photo. Try again or search by name.')));
    }
  }
}

class _SearchSheet extends StatefulWidget {
  final AppState state;
  final String defaultSlot;
  const _SearchSheet({required this.state, required this.defaultSlot});

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  String q = '';

  bool _allowed(FoodItem f) {
    final d = widget.state.profile!.diet;
    if (d == 'Vegan') return f.diet == 'vegan';
    if (d == 'Vegetarian') return f.diet != 'nonveg';
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final items = indianFoods.where((f) => f.name.toLowerCase().contains(q.toLowerCase())).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: fieldDecoration('Search Indian foods'),
              onChanged: (v) => setState(() => q = v),
            ),
          ),
          Expanded(
            child: ListView(children: [
              for (final f in items)
                ListTile(
                  title: Text(f.name),
                  subtitle: Text('${f.serving} · ${f.kcal.round()} kcal · P ${f.protein.round()} g${_allowed(f) ? "" : " · outside your diet"}'),
                  trailing: const Icon(Icons.add_circle_outline, color: BW.green),
                  onTap: () => _portion(f),
                ),
              if (items.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Text('No match. Try a simpler name, or use Scan meal.')),
            ]),
          ),
        ]),
      ),
    );
  }

  Future<void> _portion(FoodItem f) async {
    double mult = 1;
    String slot = widget.defaultSlot;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(f.name),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Portion (1 = ${f.serving})'),
            Wrap(spacing: 8, children: [
              for (final m in [0.5, 1.0, 1.5, 2.0])
                ChoiceChip(label: Text('${m}x'), selected: mult == m, onSelected: (_) => set(() => mult = m)),
            ]),
            const SizedBox(height: 12),
            const Text('Meal'),
            DropdownButton<String>(
              value: slot,
              isExpanded: true,
              items: [for (final s in mealSlots) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (v) => set(() => slot = v ?? slot),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Add')),
          ],
        ),
      ),
    );
    if (ok == true) {
      final allergies = widget.state.profile!.allergies.toLowerCase();
      widget.state.addMeal(MealEntry(
        name: f.name,
        slot: slot,
        kcal: f.kcal * mult,
        protein: f.protein * mult,
        carbs: f.carbs * mult,
        fat: f.fat * mult,
        fibre: f.fibre * mult,
      ));
      if (!mounted) return;
      if (allergies.isNotEmpty && allergies.split(RegExp(r'[,\s]+')).any((a) => a.length > 2 && f.name.toLowerCase().contains(a))) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Check this food against your listed allergies.')));
      }
      Navigator.pop(context);
    }
  }
}

class _GuessDialog extends StatefulWidget {
  final AppState state;
  final FoodGuess guess;
  final String slot;
  const _GuessDialog({required this.state, required this.guess, required this.slot});

  @override
  State<_GuessDialog> createState() => _GuessDialogState();
}

class _GuessDialogState extends State<_GuessDialog> {
  late final TextEditingController name = TextEditingController(text: widget.guess.name);
  double mult = 1;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.guess;
    return AlertDialog(
      title: const Text('Meal estimate'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (g.isMock) const DemoBadge(text: 'SAMPLE GUESS - AI NOT CONNECTED'),
        const SizedBox(height: 8),
        TextField(controller: name, decoration: fieldDecoration('Food name (edit if wrong)')),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (final m in [0.5, 1.0, 1.5, 2.0])
            ChoiceChip(label: Text('${m}x'), selected: mult == m, onSelected: (_) => setState(() => mult = m)),
        ]),
        const SizedBox(height: 10),
        Text('${(g.kcal * mult).round()} kcal · P ${(g.protein * mult).round()} g · C ${(g.carbs * mult).round()} g · F ${(g.fat * mult).round()} g'),
        const SizedBox(height: 6),
        Text('Approximate estimate only.', style: Theme.of(context).textTheme.bodySmall),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            widget.state.addMeal(MealEntry(
              name: name.text.trim().isEmpty ? g.name : name.text.trim(),
              slot: widget.slot,
              kcal: g.kcal * mult,
              protein: g.protein * mult,
              carbs: g.carbs * mult,
              fat: g.fat * mult,
              fibre: g.fibre * mult,
              estimated: true,
            ));
            Navigator.pop(context);
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
