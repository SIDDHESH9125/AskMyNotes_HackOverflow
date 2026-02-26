import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'app_state.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'chat_screen.dart';
import 'study_mode_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase Initialization Error: $e");
  }
  // Initialize Firebase
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const EduTraceApp(),
    ),
  );
}

class EduTraceApp extends StatelessWidget {
  const EduTraceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EduTrace',
      initialRoute: '/', // App starts at Login
      routes: {
        '/': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/chat': (context) => const ChatScreen(),
        '/study': (context) => const StudyModeScreen(),
      },
    );
  }
}
