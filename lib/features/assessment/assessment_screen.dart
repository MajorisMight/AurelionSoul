// lib/screens/assessment/assessment_screen.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../profile/profile_summary_screen.dart';
import '../../shared/widgets/likert_row.dart';

// A simple class to hold both the question and its category
class AssessmentQuestion {
  final String category;
  final String statement;
  const AssessmentQuestion(this.category, this.statement);
}


class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  // The questions are now stored in a list of custom objects
  static const questions = <AssessmentQuestion>[
    // Mood & Hopefulness
    AssessmentQuestion('Mood & Hopefulness', 'I felt down, depressed, or hopeless.'),
    AssessmentQuestion('Mood & Hopefulness', 'I felt hopeful and optimistic about the future.'),
    AssessmentQuestion('Mood & Hopefulness', 'I enjoyed things that I usually enjoy.'),
    AssessmentQuestion('Mood & Hopefulness', 'I felt proud of something I did.'),
    // Anxiety & Stress
    AssessmentQuestion('Anxiety & Stress', 'I worried too much about different things.'),
    AssessmentQuestion('Anxiety & Stress', 'I felt overwhelmed by my responsibilities.'),
    AssessmentQuestion('Anxiety & Stress', 'I was able to manage stress well.'),
    AssessmentQuestion('Anxiety & Stress', 'I noticed my thoughts racing.'),
    AssessmentQuestion('Anxiety & Stress', 'I felt calm and relaxed today.'),
    AssessmentQuestion('Anxiety & Stress', 'I avoided activities because of worry.'),
    // Cognitive & Psychological Functioning
    AssessmentQuestion('Cognitive Functioning', 'I found it hard to focus on tasks.'),
    AssessmentQuestion('Cognitive Functioning', 'I felt that my life has a sense of direction or meaning.'),
    AssessmentQuestion('Cognitive Functioning', 'I felt that I am a good person.'),
    AssessmentQuestion('Cognitive Functioning', 'I felt capable of handling my own life.'),
    AssessmentQuestion('Cognitive Functioning', 'I am a self-critic who is hard on myself.'),
    AssessmentQuestion('Cognitive Functioning', 'I am an all-or-nothing person, feeling either great or terrible.'),
    // Sleep & Rest
    AssessmentQuestion('Sleep & Rest', 'I had trouble falling asleep or staying asleep.'),
    AssessmentQuestion('Sleep & Rest', 'I felt well-rested when I woke up.'),
    AssessmentQuestion('Sleep & Rest', 'I stayed up late scrolling on my phone.'),
    AssessmentQuestion('Sleep & Rest', 'I felt physically tired or had low energy.'),
    // Nutrition & Hydration
    AssessmentQuestion('Nutrition & Hydration', 'I chose foods that made my body feel good.'),
    AssessmentQuestion('Nutrition & Hydration', 'I skipped meals because of stress or a busy schedule.'),
    AssessmentQuestion('Nutrition & Hydration', 'I was mindful of my water intake.'),
    AssessmentQuestion('Nutrition & Hydration', 'I felt physical discomfort related to my eating habits.'),
    // Physical Activity
    AssessmentQuestion('Physical Activity', 'I got some form of physical activity (like walking, exercise, or stretching).'),
    AssessmentQuestion('Physical Activity', 'I felt physically healthy and energetic.'),
    AssessmentQuestion('Physical Activity', 'I spent a lot of my day sitting down.'),
    // Connection & Support
    AssessmentQuestion('Connection & Support', 'I felt connected to people who care about me.'),
    AssessmentQuestion('Connection & Support', 'I had someone I could talk to about my problems.'),
    AssessmentQuestion('Connection & Support', 'I was able to give or receive help from others.'),
    AssessmentQuestion('Connection & Support', 'I felt like I belong to a community or social group.'),
    AssessmentQuestion('Connection & Support', 'I spent time with people who have a positive influence on my life.'),
    // Social Functioning
    AssessmentQuestion('Social Functioning', 'I felt lonely or isolated.'),
    AssessmentQuestion('Social Functioning', 'I felt that I have valuable things to contribute to society.'),
    AssessmentQuestion('Social Functioning', 'I felt that people are interested in me.'),
  ];

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final Box<Map> assessmentBox;

  

  Map<int, int> _answers = {};
  int _index = 0;

  @override
  void initState() {
    super.initState();
    assessmentBox = Hive.box<Map>('assessment_box');
    _loadState();
  }

  void _loadState() {
    final savedData = assessmentBox.get('current_assessment');
    if (savedData != null) {
      setState(() {
        _answers = Map<int, int>.from(savedData['answers']);
        _index = savedData['index'];
      });
    }
  }

  Future<void> _saveState() async {
    final state = {
      'index': _index,
      'answers': _answers,
    };
    await assessmentBox.put('current_assessment', state);
  }

  void _next() async { // Make the function async
    if (_index < AssessmentScreen.questions.length - 1) {
      setState(() => _index++);
      _saveState();
    } else {
      final completedBox = Hive.box('completed_assessments');
      await completedBox.put('latest_assessment', _answers);

      // 2. Set the completion flag
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('assessment_complete', true);

      // 3. Clean up the in-progress assessment
      assessmentBox.delete('current_assessment');
      

      if (mounted) {
        // **Navigate to the summary screen as per the flow**
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ProfileSummaryScreen()),
        );
      }
    }
  }

  void _back() {
    if (_index > 0) {
      setState(() {
        _index--;
      });
      _saveState();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = '${_index + 1} / ${AssessmentScreen.questions.length}';

    // Get the current question object
    final currentQuestion = AssessmentScreen.questions[_index];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(progress),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/background.jpg', fit: BoxFit.cover),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0), // Increased padding
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 2),

                  // Display the category title
                  Text(
                    currentQuestion.category.toUpperCase(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Display the statement
                  Text(
                    currentQuestion.statement,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      height: 1.3, // Improve line spacing
                    ),
                  ),
                  const SizedBox(height: 48), // Increased spacing

                  // Likert Row for answers
                  LikertRow(
                    value: _answers[_index],
                    onChanged: (v) {
                      setState(() {
                        _answers[_index] = v;
                      });
                      _saveState();
                      Future.delayed(
                        const Duration(milliseconds: 250),
                        _next,
                      );
                    },
                  ),
                  const Spacer(flex: 3),

                  // Back button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _index > 0 ? _back : null,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black.withOpacity(0.2),
                        ),
                        child: const Text('Back'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}