import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'LabAssistant.dart';
import 'LabScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Object? startupError;
  LabAssistantService? assistant;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    assistant = LabAssistantService(labContext: 'Empty 250 mL beaker');
  } catch (e) {
    startupError = e;
  }

  runApp(
    ChemistryLabApp(
      assistant: assistant,
      startupError: startupError,
    ),
  );
}

class ChemistryLabApp extends StatelessWidget {
  const ChemistryLabApp({
    super.key,
    this.assistant,
    this.startupError,
  });

  final LabAssistantService? assistant;
  final Object? startupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chemistry Lab Sim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: startupError != null
          ? Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Text('Startup error:\n$startupError'),
                ),
              ),
            )
          : LabScreen(assistant: assistant!),
    );
  }
}
