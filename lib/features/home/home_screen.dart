// lib/features/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/state/xp_state.dart';
import '../../shared/utils/date_helpers.dart'; // Helper to check if it's a new day

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class ChecklistItem {
  final String title;
  final String note;
  bool isCompleted;
  bool isExpanded;

  ChecklistItem({
    required this.title,
    required this.note,
    this.isCompleted = false,
    this.isExpanded = false,
  });
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'there';
  bool _showMoodCheckIn = false;

  @override
  void initState() {
    super.initState();
    // Fetch user data and check if the mood card should be shown
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCheckInString = prefs.getString('lastMoodCheckInDate');

    // Check if the last check-in was on a previous day
    final shouldShow = hasDayChanged(lastCheckInString);

    if (mounted) {
      setState(() {
        _userName = prefs.getString('user_name') ?? 'there';
        _showMoodCheckIn = shouldShow;
      });
    }
  }

  /// Called when the user submits their mood.
  void _onMoodSubmitted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastMoodCheckInDate', DateTime.now().toIso8601String());

    if (mounted) {
      // Award XP
      context.read<XpState>().awardDailyCheckIn();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✨ +5 XP! Thanks for checking in.')),
      );
      // Hide the card for the rest of the day
      setState(() {
        _showMoodCheckIn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _Header(userName: _userName),
          const SizedBox(height: 24),

          // Conditionally show the mood check-in card
          if (_showMoodCheckIn) ...[
            _MoodCheckInCard(onMoodSubmitted: _onMoodSubmitted),
            const SizedBox(height: 24),
          ],

          _WeeklyFocusSection(),
        ],
      ),
    );
  }
}

// --- Reusable UI Components ---

class _Header extends StatelessWidget {
  final String userName;
  const _Header({required this.userName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Watch for changes in XP state to update the UI
    final xp = context.watch<XpState>().xp;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            'Hello, $userName',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            '$xp XP',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _MoodCheckInCard extends StatefulWidget {
  final VoidCallback onMoodSubmitted;
  const _MoodCheckInCard({required this.onMoodSubmitted});

  @override
  State<_MoodCheckInCard> createState() => _MoodCheckInCardState();
}

class _MoodCheckInCardState extends State<_MoodCheckInCard> {
  double _moodValue = 3.0;
  final List<String> _moodLabels = ['Very Bad', 'Bad', 'Okay', 'Good', 'Excellent'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How are you feeling today?',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Slider(
            min: 1,
            max: 5,
            divisions: 4,
            value: _moodValue,
            label: _moodLabels[_moodValue.toInt() - 1],
            onChanged: (v) => setState(() => _moodValue = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onMoodSubmitted,
              child: const Text('Save Mood'),
            ),
          )
        ],
      ),
    );
  }
}

class _WeeklyFocusSection extends StatefulWidget {
  @override
  State<_WeeklyFocusSection> createState() => _WeeklyFocusSectionState();
}

class _WeeklyFocusSectionState extends State<_WeeklyFocusSection> {
  // --- STATE ---
  // Using the data model to manage the state of each item.
  final List<ChecklistItem> _dailyTasks = [
    ChecklistItem(
      title: 'Curiosity Question',
      note: 'Pick one person you interact with (classmate, colleague, shopkeeper, family).Ask them a small but non-generic question like: “What’s something you’re looking forward to today?”',
    ),
    ChecklistItem(
      title: 'The 2-Minute Share',
      note: 'Share one small piece of your own day (an observation, funny thought, or challenge) with someone.',
    ),
    ChecklistItem(
      title: 'Notice & Name',
      note: 'During one conversation, silently notice one thing about the other person (tone, energy, expression).Name it out loud if appropriate: “You seem really energized today” or “That made you laugh hard!”'
    ),
  ];

  final List<ChecklistItem> _microGoals = [
    ChecklistItem(
      title: 'Curate and Share a Mini-Interest Showcase',
      note: 'Choose a personal interest, hobby, or creative pursuit (like a favorite playlist, short story, or a set of interesting articles) and present it to a small group—could be friends, colleagues, or an online community.',
    ),
    ChecklistItem(
      title: 'Host a Mini “Observation Challenge”',
      note: 'Initiate a casual group activity where everyone observes and shares small, meaningful details about their environment or experiences—like a “notice something new” challenge in a café or park.',
    ),
    ChecklistItem(
      title: 'Create a “Social Micro-Experiment”',
      note: 'Plan a small, intentional experiment in social interaction, such as giving a genuine compliment to a stranger, asking an open-ended question to someone you meet, or initiating a short, positive connection with someone in your routine space.',
    ),
  ];

  // --- METHODS ---

  void _showMicroGoalNoteDialog(ChecklistItem goal) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (dContext) => AlertDialog(
        title: const Text('Add a Note'),
        content: TextField(
          controller: noteController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '(Optional) How did it go?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dContext);
              setState(() => goal.isCompleted = true);
              context.read<XpState>().awardDailyGoal(); // Award +10 XP for goal
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🎉 Goal complete! +10 XP')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "This Week's Focus",
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
            // ... (The focus description container remains the same)
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Social Functioning',
                  style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cultivating meaningful connections and feeling valued in your community.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            )),
        const SizedBox(height: 24),
        _buildTaskList(
          theme: theme,
          title: 'Daily Tasks',
          icon: Icons.task_alt_rounded,
          items: _dailyTasks,
          isMicroGoal: false,
        ),
        const SizedBox(height: 24),
        _buildTaskList(
          theme: theme,
          title: 'Micro Goals',
          icon: Icons.rocket_launch_rounded,
          items: _microGoals,
          isMicroGoal: true,
        ),
      ],
    );
  }

  Widget _buildTaskList({
    required ThemeData theme,
    required String title,
    required IconData icon,
    required List<ChecklistItem> items,
    required bool isMicroGoal,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: theme.colorScheme.secondary, size: 20),
            const SizedBox(width: 8),
            Text(title, style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => _ChecklistItemTile(
            item: item,
            onCheck: (isCompleted) {
              if (isCompleted) {
                if (isMicroGoal) {
                  _showMicroGoalNoteDialog(item);
                } else {
                  setState(() => item.isCompleted = true);
                  context.read<XpState>().awardDailyCheckIn(); // Award +5 XP for task
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Task complete! +5 XP')),
                  );
                }
              } else {
                // Allow unchecking
                setState(() => item.isCompleted = false);
              }
            },
            onTap: () => setState(() => item.isExpanded = !item.isExpanded),
          ),
        ),
      ],
    );
  }
}

// --- NEW WIDGET FOR AN INTERACTIVE CHECKLIST ITEM ---

class _ChecklistItemTile extends StatelessWidget {
  final ChecklistItem item;
  final VoidCallback onTap;
  final ValueChanged<bool> onCheck;

  const _ChecklistItemTile({
    required this.item,
    required this.onTap,
    required this.onCheck,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(
                    value: item.isCompleted,
                    onChanged: (value) => onCheck(value ?? false),
                  ),
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: item.isCompleted
                            ? theme.textTheme.bodyMedium?.color
                            : theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
              // Animated visibility for the note
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Container(
                  width: double.infinity,
                  padding: item.isExpanded
                      ? const EdgeInsets.fromLTRB(16, 0, 16, 8)
                      : EdgeInsets.zero,
                  child: item.isExpanded
                      ? Text(
                          "Note: ${item.note}",
                          style: theme.textTheme.bodyMedium,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}