import 'package:flutter/material.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BodywiseApp());
}

class BodywiseApp extends StatefulWidget {
  const BodywiseApp({super.key});

  @override
  State<BodywiseApp> createState() => _BodywiseAppState();
}

class _BodywiseAppState extends State<BodywiseApp> {
  final state = AppState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BODYWISE AI',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (!state.loaded) {
            return const Scaffold(body: Center(child: CircularProgressIndicator(color: BW.green)));
          }
          if (state.profile == null) return OnboardingScreen(state: state);
          return Shell(state: state);
        },
      ),
    );
  }
}
