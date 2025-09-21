// lib/features/progress/progress_screen.dart

import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// --- DATA MODELS FOR PLACEHOLDER CONTENT ---

class JournalEntry {
  final DateTime date;
  final String title;
  final String content;
  JournalEntry({required this.date, required this.title, required this.content});
}

class MicroGoal {
  final String title;
  final String userNote;
  MicroGoal({required this.title, required this.userNote});
}

// --- MAIN PROGRESS SCREEN WIDGET ---

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Using a TabController to manage the different progress sections
    return DefaultTabController(
      length: 5, // The number of tabs
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Progress'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Overall'),
              Tab(text: 'Daily Check-in'),
              Tab(text: 'Journals'),
              Tab(text: 'Weekly'),
              Tab(text: 'Activities'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _OverallMoodTab(),
            _DailyCheckInTab(),
            _JournalsTab(),
            _WeeklyTab(),
            _ActivitiesTab(),
          ],
        ),
      ),
    );
  }
}

// --- TAB 1: OVERALL MOOD ---

class _OverallMoodTab extends StatelessWidget {
  const _OverallMoodTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scoreCategories = {
      'Mood & Hopefulness': Random().nextInt(40) + 60, // Scores from 60-99
      'Anxiety & Stress': Random().nextInt(40) + 40,
      'Cognitive Functioning': Random().nextInt(30) + 65,
      'Sleep & Rest': Random().nextInt(40) + 30,
      'Nutrition & Hydration': Random().nextInt(30) + 50,
      'Physical Activity': Random().nextInt(50) + 45,
      'Connection & Support': Random().nextInt(25) + 70,
      'Social Functioning': Random().nextInt(30) + 60,
    };

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Main Score Meter
        SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: 0.53,
                  strokeWidth: 12,
                  backgroundColor: theme.colorScheme.surface,
                  color: theme.colorScheme.primary,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '53',
                    style: theme.textTheme.displaySmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text('/ 100', style: theme.textTheme.titleMedium),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Score Categories List
        ...scoreCategories.entries.map((entry) {
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5)),
            ),
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: entry.value / 100.0,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${entry.value}/100',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}

// --- TAB 2: DAILY MOOD CHECK-IN ---

class _DailyCheckInTab extends StatelessWidget {
  const _DailyCheckInTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Dummy data for the mood chart (1-5)
    final List<FlSpot> spots = [
      const FlSpot(0, 3), // Mon
      const FlSpot(1, 4), // Tue
      const FlSpot(2, 2), // Wed
      const FlSpot(3, 3), // Thu
      const FlSpot(4, 5), // Fri
      const FlSpot(5, 4), // Sat
      const FlSpot(6, 4), // Sun
    ];

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Weekly Mood Trend', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Track your daily feelings to notice patterns over time.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(days[value.toInt()]),
                        );
                      },
                    ),
                  ),
                ),
                minY: 1,
                maxY: 5,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: theme.colorScheme.primary,
                    barWidth: 4,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: theme.colorScheme.primary.withOpacity(0.2),
                    ),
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

// --- TAB 3: JOURNALS ---

class _JournalsTab extends StatelessWidget {
  const _JournalsTab();

  @override
  Widget build(BuildContext context) {
    // Placeholder journal data
    final List<JournalEntry> journals = [
      JournalEntry(
        date: DateTime.now().subtract(const Duration(days: 2)),
        title: 'A Moment of Clarity',
        content:
            'Today felt different. While walking, I noticed the small details—the way the light filtered through the leaves. It was a simple, quiet moment that brought a surprising amount of peace.',
      ),
      JournalEntry(
        date: DateTime.now().subtract(const Duration(days: 5)),
        title: 'Feeling Overwhelmed',
        content:
            'Work has been piling up, and it feels like I\'m constantly running behind. I need to find a better way to manage my time and stress. Maybe breaking tasks into smaller pieces would help.',
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: journals.length,
      itemBuilder: (context, index) {
        final journal = journals[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(journal.title),
            subtitle: Text(DateFormat.yMMMd().format(journal.date)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => showDialog(
              context: context,
              builder: (dContext) => AlertDialog(
                title: Text(journal.title),
                content: Text(journal.content),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dContext).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// --- TAB 4: WEEKLY ---

class _WeeklyTab extends StatelessWidget {
  const _WeeklyTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: const Text('14/9/25 - 21/9/25'),
            subtitle: const Text('Focus: Social Functioning'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => _showWeeklyDetails(context),
          ),
        ),
        // Add more Card widgets here for past weeks
      ],
    );
  }

  void _showWeeklyDetails(BuildContext context) {
    // Dummy data for the weekly details dialog
    final List<String> dailyTasks = List.generate(10, (i) => 'Completed Task #${i + 1}');
    final List<MicroGoal> microGoals = [
      MicroGoal(
        title: 'Plan an outdoor activity with a friend',
        userNote: 'I went to watch Tron: Ares with my friend JayW, it was fun!',
      ),
      MicroGoal(
        title: 'Practice active listening',
        userNote: 'Had a long chat with my sister and focused on just listening without interrupting. It felt good.',
      ),
      MicroGoal(
        title: 'Send a thoughtful message',
        userNote: 'Sent a nice text to a coworker who seemed down. They really appreciated it.',
      ),
    ];

    showDialog(
      context: context,
      builder: (dContext) => AlertDialog(
        title: const Text('Week of 14/9/25'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text('Summary', style: TextStyle(fontWeight: FontWeight.bold)),
              const Text('This week focused on building social connections.'),
              const Divider(height: 24),
              const Text('Completed Daily Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
              ...dailyTasks.map((task) => Text('• $task')),
              const Divider(height: 24),
              const Text('Completed Micro-Goals', style: TextStyle(fontWeight: FontWeight.bold)),
              ...microGoals.map((goal) => Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ${goal.title}', style: const TextStyle(fontWeight: FontWeight.w500)),
                    Padding(
                      padding: const EdgeInsets.only(left: 12.0, top: 4.0),
                      child: Text('Note: "${goal.userNote}"', style: const TextStyle(fontStyle: FontStyle.italic)),
                    ),
                  ],
                ),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}


// --- TAB 5: ACTIVITIES ---

class _ActivitiesTab extends StatelessWidget {
  const _ActivitiesTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.self_improvement_rounded),
            title: const Text('Mindful Breathing'),
            subtitle: Text(DateFormat.yMMMd().format(DateTime.now().subtract(const Duration(days: 1)))),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.wb_sunny_rounded),
            title: const Text('Catching Sunrise'),
            subtitle: Text(DateFormat.yMMMd().format(DateTime.now().subtract(const Duration(days: 4)))),
          ),
        ),
      ],
    );
  }
}