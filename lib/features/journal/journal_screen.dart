// lib/features/journal/journal_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/state/xp_state.dart';
import '../../shared/utils/date_helpers.dart'; // We'll reuse this helper

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  // --- STATE VARIABLES ---
  final _journalController = TextEditingController();
  Timer? _hintTimer;
  int _currentHintIndex = 0;

  bool _isLoading = true;
  bool _hasSubmittedToday = false;

  static const List<String> _journalHints = [
    'What went well today?',
    'What was a challenge you faced?',
    'Describe a small win to celebrate...',
    'What are you grateful for right now?',
    'How are you feeling, really?',
  ];

  // --- LIFECYCLE & LOGIC ---

  @override
  void initState() {
    super.initState();
    _checkSubmissionStatus();

    // Start/stop hint animation based on whether the text field is empty
    _journalController.addListener(() {
      if (_journalController.text.isEmpty) {
        _startHintAnimation();
      } else {
        _stopHintAnimation();
      }
    });
  }

  /// Checks SharedPreferences to see if an entry was made today.
  Future<void> _checkSubmissionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final lastEntryString = prefs.getString('lastJournalEntryDate');
    final submittedToday = !hasDayChanged(lastEntryString);

    if (mounted) {
      setState(() {
        _hasSubmittedToday = submittedToday;
        _isLoading = false;
      });

      if (!submittedToday) {
        _startHintAnimation();
      }
    }
  }

  /// Cycles through the hint texts.
  void _startHintAnimation() {
    // Ensure we don't start multiple timers
    if (_hintTimer?.isActive ?? false) return;

    _hintTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _currentHintIndex = (_currentHintIndex + 1) % _journalHints.length;
        });
      }
    });
  }

  void _stopHintAnimation() {
    _hintTimer?.cancel();
  }

  @override
  void dispose() {
    _journalController.dispose();
    _stopHintAnimation();
    super.dispose();
  }

  /// Handles the journal submission logic.
  Future<void> _submitJournal() async {
    if (_journalController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your journal entry cannot be empty.')),
      );
      return;
    }

    // Stop the keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    // Update state and save
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastJournalEntryDate', DateTime.now().toIso8601String());

    if (mounted) {
      context.read<XpState>().awardWeeklyReflection(); // Using existing XP method
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✨ +20 XP! Journal entry saved.')),
      );
      setState(() {
        _hasSubmittedToday = true;
      });
    }
  }

  // --- UI BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateFormat.yMMMMd().format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Journal', style: theme.textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(today, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.secondary)),
              const SizedBox(height: 24),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _hasSubmittedToday
                          ? _buildSubmittedView(theme)
                          : _buildJournalView(theme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI HELPER WIDGETS ---

  /// The main view for writing a journal entry.
  Widget _buildJournalView(ThemeData theme) {
    return Column(
      key: const ValueKey('journalView'),
      children: [
        Expanded(
          child: TextField(
            controller: _journalController,
            maxLines: null, // Allows the field to expand infinitely
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              // Animated hint text
              hintText: _journalHints[_currentHintIndex],
              hintStyle: TextStyle(color: theme.hintColor.withOpacity(0.6)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitJournal,
            child: const Text('Save Entry'),
          ),
        ),
      ],
    );
  }

  /// The view shown after the user has submitted for the day.
  Widget _buildSubmittedView(ThemeData theme) {
    return Container(
      key: const ValueKey('submittedView'),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline_rounded,
              color: theme.colorScheme.primary, size: 60),
          const SizedBox(height: 16),
          Text(
            "Great work!",
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            "You've written down your thoughts for today. Come back tomorrow for a fresh start.",
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}