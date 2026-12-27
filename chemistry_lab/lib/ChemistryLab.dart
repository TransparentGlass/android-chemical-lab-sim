import 'package:flame/game.dart';

class ChemistryLabGame extends FlameGame {
  static const chatOverlayId = 'gemini_chat';
  String currentBeakerSummary = 'Empty 250 mL beaker';

  void toggleAssistant() {
    overlays.toggle(chatOverlayId);
  }
}
