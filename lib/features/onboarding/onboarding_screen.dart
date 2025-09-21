// lib/features/onboarding/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../assessment/assessment_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // --- STATE VARIABLES ---
  final _pageController = PageController();

  // Step 1: User Info
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String? _gender;

  // Step 2: Disclaimer
  bool _disclaimerAccepted = false;

  bool _loading = true;

  static const _genderOptions = [
    'Female',
    'Male',
    'Non-binary',
    'Other',
    'Prefer not to say',
  ];

  // --- LIFECYCLE & LOGIC ---

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = prefs.getString('user_name') ?? '';
      final age = prefs.getInt('user_age');
      _ageController.text = age != null ? age.toString() : '';
      _gender = prefs.getString('user_gender');
      _loading = false;
    });
  }

  /// Validates and saves user info, then proceeds to the disclaimer.
  Future<void> _saveAndProceedToDisclaimer() async {
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();
    final age = int.tryParse(ageText);

    if (name.isEmpty || age == null || age <= 0 || _gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid name, age, and gender.'),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setInt('user_age', age);
    await prefs.setString('user_gender', _gender!);

    // Set the completion flag here. If the user quits after this step,
    // the onboarding is considered complete.
    await prefs.setBool('onboarding_complete', true);

    // Animate to the next page
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  /// Proceeds to the pre-assessment message.
  void _proceedToPreAssessment() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  /// Navigates to the main assessment screen.
  void _navigateToAssessment() {
    // Use pushReplacement so the user can't navigate back to this screen.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AssessmentScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  // --- UI BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Common background for all steps
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: theme.scaffoldBackgroundColor);
              },
            ),
          ),
          // PageView manages the different steps with smooth transitions
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(), // Disable manual swiping
            children: [
              _buildUserInfoStep(theme),
              _buildDisclaimerStep(theme),
              _buildPreAssessmentStep(theme),
            ],
          ),
        ],
      ),
    );
  }

  // --- UI HELPER WIDGETS FOR EACH STEP ---

  /// A wrapper to provide the consistent card UI for each step.
  Widget _buildStepContainer({required Widget child}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          // Uses the theme color you defined
          color: Theme.of(context).cardColor.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: child,
          ),
        ),
      ),
    );
  }

  /// **Step 1: Collects user's name, age, and gender.**
  Widget _buildUserInfoStep(ThemeData theme) {
    return _buildStepContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Let\'s get started with a few details to personalize your experience.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ageController,
            decoration: const InputDecoration(labelText: 'Age'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 12),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Gender'),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _gender,
                isExpanded: true,
                hint: const Text('Select gender'),
                items: _genderOptions
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveAndProceedToDisclaimer,
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  /// **Step 2: Displays the disclaimer and requires acknowledgement.**
  Widget _buildDisclaimerStep(ThemeData theme) {
    return _buildStepContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Before We Start', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(
            'This app supports your wellness journey. It is not a replacement for professional therapy or medical advice.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('I understand'),
            value: _disclaimerAccepted,
            onChanged: (bool? value) {
              setState(() {
                _disclaimerAccepted = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              // Button is disabled until the checkbox is ticked
              onPressed: _disclaimerAccepted ? _proceedToPreAssessment : null,
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  /// **Step 3: Informs the user about the upcoming assessment.**
  Widget _buildPreAssessmentStep(ThemeData theme) {
    return _buildStepContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "You're all set! Now, please answer some questions to help us understand your needs. Your responses are confidential and used to provide personalized support.",
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _navigateToAssessment,
              child: const Text('Begin Assessment'),
            ),
          ),
        ],
      ),
    );
  }
}