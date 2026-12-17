import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class CoachScreen extends StatefulWidget {
  final AppState state;
  final AiService ai;
  const CoachScreen({super.key, required this.state, required this.ai});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  bool busy = false;

  static const suggestions = [
    'What should I eat for breakfast?',
    'How many steps today?',
    'Am I meeting my protein target?',
    'Suggest a healthy Indian dinner',
    'How can I improve my sleep?',
  ];

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final t = text.trim();
    if (t.isEmpty || busy) return;
    input.clear();
    widget.state.addChat(ChatMsg(true, t));
    setState(() => busy = true);
    final reply = await widget.ai.chat(widget.state, t);
    widget.state.addChat(ChatMsg(false, reply));
    if (!mounted) return;
    setState(() => busy = false);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final msgs = widget.state.chat;
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(children: [
            Expanded(child: Text('AI Coach', style: Theme.of(context).textTheme.headlineSmall)),
            if (!AiConfig.live) const DemoBadge(text: 'OFFLINE REPLIES'),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Disclaimer('Wellness guidance only, not medical advice. In an emergency contact local emergency services (112 in India).'),
        ),
        Expanded(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.all(20),
            children: [
              if (msgs.isEmpty)
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final s in suggestions) ActionChip(label: Text(s), onPressed: () => _send(s)),
                ]),
              for (final m in msgs)
                Align(
                  alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                    decoration: BoxDecoration(
                      color: m.fromUser ? BW.green : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(m.text, style: TextStyle(color: m.fromUser ? Colors.white : BW.ink, height: 1.35)),
                  ),
                ),
              if (busy) const Padding(padding: EdgeInsets.all(8), child: Text('Thinking...')),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: input,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: fieldDecoration('Ask your coach'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: BW.green),
              onPressed: () => _send(input.text),
              icon: const Icon(Icons.send),
            ),
          ]),
        ),
      ]),
    );
  }
}
