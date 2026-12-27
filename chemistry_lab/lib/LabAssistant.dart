import 'package:firebase_ai/firebase_ai.dart';

class LabAssistantService {
  late final ChatSession _chat;

  LabAssistantService({String labContext = 'Idle bench'}) {
    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(
        'You are a concise chemistry lab safety and reaction tutor. '
        'Current bench state: $labContext',
      ),
    );
    _chat = model.startChat();
  }

  Stream<String> sendMessageStream(String prompt) async* {
    final response = _chat.sendMessageStream(Content.text(prompt));
    await for (final chunk in response) {
      final text = chunk.text;
      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }
}
