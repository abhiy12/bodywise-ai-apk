import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'activity.dart';
import 'coach.dart';
import 'food.dart';
import 'home.dart';
import 'reports.dart';

class Shell extends StatefulWidget {
  final AppState state;
  const Shell({super.key, required this.state});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  final ai = AiService();

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = [
      HomeScreen(state: s),
      FoodScreen(state: s, ai: ai),
      ActivityScreen(state: s),
      ReportsScreen(state: s),
      CoachScreen(state: s, ai: ai),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: BW.soft,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: BW.deep), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.restaurant_outlined), selectedIcon: Icon(Icons.restaurant, color: BW.deep), label: 'Food'),
          NavigationDestination(icon: Icon(Icons.directions_walk), selectedIcon: Icon(Icons.directions_walk, color: BW.deep), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart, color: BW.deep), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome, color: BW.deep), label: 'AI Coach'),
        ],
      ),
    );
  }
}
