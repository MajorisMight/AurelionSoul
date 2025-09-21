import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:healthe/gemini_service/gemini_service.dart';
import '../../shell/app_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Data models to hold the parsed LLM response
class ProfileInsights {
  final String personalMessage;
  final int wellnessScore;
  final List<String> strengths;
  final List<String> focusAreas;

  ProfileInsights({
    required this.personalMessage,
    required this.wellnessScore,
    required this.strengths,
    required this.focusAreas,
  });

  // Factory to create an instance from a JSON map
  factory ProfileInsights.fromJson(Map<String, dynamic> json) {
    return ProfileInsights(
      personalMessage: json['personalMessage'] as String,
      wellnessScore: json['wellnessScore'] as int,
      strengths: List<String>.from(json['strengths']),
      focusAreas: List<String>.from(json['focusAreas']),
    );
  }
}

class ProfileSummaryScreen extends StatefulWidget {
  const ProfileSummaryScreen({super.key});

  @override
  State<ProfileSummaryScreen> createState() => _ProfileSummaryScreenState();
}

class _ProfileSummaryScreenState extends State<ProfileSummaryScreen> {
  // State variables to hold the fetched data, loading, and error states
  ProfileInsights? _insights;
  bool _isLoading = true;
  String? _error;
  late SharedPreferences prefs;

  @override
  void initState() {
    super.initState();
    _fetchInsights();
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();
  }

  // --- This is the core logic update ---
  Future<void> _fetchInsights() async {
    try {
      // 1. Get the completed assessment answers from Hive
      final completedBox = Hive.box('completed_assessments');
      final answersData = completedBox.get('latest_assessment');

      if (answersData == null || answersData is! Map) {
        throw Exception('Assessment data not found or is invalid.');
      }
      final answers = Map<int, int>.from(answersData);

      // 2. Call the Gemini Service with the answers
      final geminiService = GeminiService();
      final fetchedInsights = await geminiService.getInsights(answers);

      // 3. Update the state with the fetched data
      if (mounted) {
        setState(() {
          _insights = fetchedInsights;
          _isLoading = false;
        });
      }
    } catch (e) {
      // 4. Handle any errors during the process
      if (mounted) {
        setState(() {
          _error = 'Failed to generate your profile. Please try again later.';
          _isLoading = false;
        });
      }
      print("Error in _fetchInsights: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Your Wellness Snapshot'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg', // Using the same asset for consistency
              fit: BoxFit.cover,
            ),
          ),
          // Frosted Glass Effect
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // Main Content
          SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : _buildContentView(_insights!),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: Colors.white)),
      );
    }
    if (_insights != null) {
      return _buildContentView(_insights!);
    }
    return const Center(
      child: Text(
        'Something went wrong.',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildContentView(insights) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // This would display the user's actual info
        _ProfileHeader(
          name: prefs.getString('user_name') ?? 'Unknown',
          age: prefs.getInt('user_age') ?? 0,
          gender: prefs.getString('user_gender') ?? 'Unknown',
        ),
        const SizedBox(height: 16),
        _InsightMessageCard(message: insights.personalMessage),
        const SizedBox(height: 24),
        _WellnessScoreIndicator(score: insights.wellnessScore),
        const SizedBox(height: 24),
        _SummaryCard(
          icon: Icons.star_rounded,
          title: 'Your Strengths',
          bullets: insights.strengths,
          color: Colors.green.shade400,
        ),
        const SizedBox(height: 16),
        _SummaryCard(
          icon: Icons.track_changes_rounded,
          title: 'Areas for Focus',
          bullets: insights.focusAreas,
          color: Colors.orange.shade400,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AppShell()),
                (route) => false,
              );
            },
            child: const Text('Start My Journey'),
          ),
        ),
      ],
    );
  }
}

// --- Reusable UI Components ---

class _ProfileHeader extends StatelessWidget {
  final String name;
  final int age;
  final String gender;
  const _ProfileHeader({
    required this.name,
    required this.age,
    required this.gender,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: theme.textTheme.headlineLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$age • $gender',
          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}

class _InsightMessageCard extends StatelessWidget {
  final String message;
  const _InsightMessageCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.psychology_outlined,
            color: Colors.white70,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WellnessScoreIndicator extends StatelessWidget {
  final int score;
  const _WellnessScoreIndicator({required this.score});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scoreColor = score > 75
        ? Colors.greenAccent
        : (score > 50 ? Colors.yellowAccent : Colors.orangeAccent);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 8,
                  color: scoreColor,
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
                Center(
                  child: Text(
                    score.toString(),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall Wellness Score',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A snapshot of your current mental and emotional balance.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> bullets;
  final Color color;
  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.bullets,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Icon(Icons.circle, size: 6, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      b,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4, color: const Color.fromARGB(255, 202, 202, 202)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
