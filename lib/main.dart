import 'package:flutter/material.dart';
import 'package:healthe/features/onboarding/message_screen.dart';
import 'app/app.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:healthe/features/onboarding/onboarding_screen.dart';
import 'package:healthe/features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  await Hive.initFlutter();
  await Hive.openBox<Map>('assessment_box');
  await Hive.openBox('completed_assessments');
  // Initialize SharedPreferences to check completion status

  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();

  // Check if onboarding is complete. Default to false if not set.
  final bool isOnboardingComplete =
      prefs.getBool('onboarding_complete') ?? false;
  final bool isAssessmentComplete =
      prefs.getBool('assessment_complete') ?? false;

  Widget initialScreen;
  if (isAssessmentComplete) {
    // If assessment is done, user is fully set up.
    initialScreen = const HomeScreen();
  } else if (isOnboardingComplete) {
    // If only onboarding is done, start them at the message screen to continue.
    initialScreen = const MessageScreen();
  } else {
    // If nothing is done, start with onboarding.
    initialScreen = const OnboardingScreen();
  }

  runApp(MindMateApp(initialScreen: initialScreen));
}
