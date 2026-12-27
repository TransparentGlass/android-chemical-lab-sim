import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'ChemistryLab.dart';
import 'LabAssistant.dart';

class LabScreen extends StatefulWidget {
  const LabScreen({super.key, required this.assistant});

  final LabAssistantService assistant;

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  final ChemistryLabGame game = ChemistryLabGame();
  final TextEditingController controller = TextEditingController();
  final List<({bool isUser, String text})> messages = [];

  bool isStreaming = false;
  bool isAssistantOpen = true;
  int bubbleCount = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _toggleAssistant() {
    setState(() => isAssistantOpen = !isAssistantOpen);
  }

  void _addBubble() {
    setState(() => bubbleCount++);
  }

  void _removeBubble() {
    setState(() => bubbleCount = 0);
  }

  Future<void> _send() async {
    final prompt = controller.text.trim();
    if (prompt.isEmpty || isStreaming) return;
    controller.clear();

    setState(() {
      messages.add((isUser: true, text: prompt));
      messages.add((isUser: false, text: ''));
      isStreaming = true;
    });

    try {
      await for (final delta in widget.assistant.sendMessageStream(prompt)) {
        if (!mounted) return;
        setState(() {
          final last = messages.removeLast();
          messages.add((isUser: false, text: last.text + delta));
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final last = messages.removeLast();
        messages.add((isUser: false, text: '${last.text}\nError: $e'));
      });
    } finally {
      if (mounted) setState(() => isStreaming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),

          // Rectangle (Beaker)
          Center(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 150,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.16),
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Stack(
                    children: [
                      for (var i = 0; i < bubbleCount; i++)
                        Positioned(
                          left: 12.0 + ((i * 23) % 110),
                          bottom: 8.0 + ((i ~/ 5) * 14).toDouble().clamp(0, 56),
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue.withValues(alpha: 0.25),
                              border: Border.all(color: Colors.teal.shade700, width: 1),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Remove Bubbles Button
          Positioned(
            top: 36,
            right: 128,
            child: FloatingActionButton.small(
              heroTag: 'removeBubbleFab',
              onPressed: _removeBubble,
              child: const Icon(Icons.science),
            )
          ),

          // Add Bubbles Button
          Positioned(
            top: 36,
            right: 72,
            child: FloatingActionButton.small(
              heroTag: 'addBubbleFab',
              onPressed: _addBubble,
              child: const Icon(Icons.bubble_chart),
            ),
          ),

          // Open AI Button
          Positioned(
            top: 36,
            right: 16,
            child: FloatingActionButton.small(
              heroTag: 'chatFab',
              onPressed: _toggleAssistant,
              child: const Icon(Icons.chat),
            ),
          ),

          // Lab Assistant (AI Chatbox)
          if (isAssistantOpen)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: Material(
                  elevation: 8,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox(
                    height: 360,
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('Lab Assistant'),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                setState(() => isAssistantOpen = false),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: messages.length,
                            itemBuilder: (_, i) => ListTile(
                              title: Text(messages[i].text),
                              subtitle: Text(
                                messages[i].isUser ? 'You' : 'Gemini',
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(controller: controller),
                            ),
                            IconButton(
                              icon: const Icon(Icons.send),
                              onPressed: isStreaming ? null : _send,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // 4. Floating toggle button
          Positioned(
            top: 36,
            right: 16,
            child: FloatingActionButton.small(
              onPressed: _toggleAssistant,
              child: const Icon(Icons.chat),
            ),
          ),
        ],
      ),
    );
  }
}
