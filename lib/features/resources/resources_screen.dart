// lib/features/activities/activities_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Using a ListView to create a scrollable feed of activities
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: const [
          _Header(),
          SizedBox(height: 16),
          _ArticleCard(
            category: 'READING',
            title: 'The Art of Meaningful Conversation',
            summary:
                'Discover five simple techniques to deepen your connections with others and move beyond small talk.',
            imageUrl: 'https://images.unsplash.com/photo-1521791136064-7986c2920216?w=800',
            articleUrl: 'https://www.mindful.org/the-art-of-meaningful-conversation/',
          ),
          SizedBox(height: 16),
          _VideoCard(
            category: 'WATCH',
            title: 'Why We Get Lonely, and How to Combat It',
            creator: 'by Kurzgesagt – In a Nutshell',
            imageUrl: 'https://img.youtube.com/vi/n3Xv_g3g-mA/hqdefault.jpg',
            videoUrl: 'https://www.youtube.com/watch?v=n3Xv_g3g-mA',
          ),
          SizedBox(height: 16),
          _ExerciseCard(
            title: 'Active Listening Practice',
            duration: '10 Min',
            description:
                'Pair up with a friend. For five minutes, just listen to them without interrupting. Then, switch roles.',
          ),
          SizedBox(height: 16),
          _FactCard(),
          SizedBox(height: 16),
          _MusicCard(
            trackName: 'Weightless',
            artist: 'by Marconi Union',
            musicUrl: 'https://www.youtube.com/watch?v=UfcAVejslrU',
          ),
        ],
      ),
    );
  }
}

// --- UI Components for the Activities Feed ---

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Today's Activities", style: theme.textTheme.displaySmall),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            'Focus: Social Functioning',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// A generic card for articles and videos with an image header
class _ContentCard extends StatelessWidget {
  final String category;
  final String title;
  final String summary;
  final String imageUrl;
  final String buttonText;
  final VoidCallback onButtonPressed;

  const _ContentCard({
    required this.category,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.buttonText,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias, // Ensures the image respects the border radius
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image header
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: theme.colorScheme.surface),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(summary, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onButtonPressed,
                    child: Text(buttonText),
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

class _ArticleCard extends StatelessWidget {
  final String category, title, summary, imageUrl, articleUrl;
  const _ArticleCard({
    required this.category,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.articleUrl,
  });

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      category: category,
      title: title,
      summary: summary,
      imageUrl: imageUrl,
      buttonText: 'Read More',
      onButtonPressed: () => _launchUrl(articleUrl),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final String category, title, creator, imageUrl, videoUrl;
  const _VideoCard({
    required this.category,
    required this.title,
    required this.creator,
    required this.imageUrl,
    required this.videoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      category: category,
      title: title,
      summary: creator,
      imageUrl: imageUrl,
      buttonText: 'Watch Now',
      onButtonPressed: () => _launchUrl(videoUrl),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final String title, duration, description;
  const _ExerciseCard({
    required this.title,
    required this.duration,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.self_improvement_rounded,
                    color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('EXERCISE',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(duration, style: theme.textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(description, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 28),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Studies show that people with strong social relationships have a 50% increased likelihood of survival.',
            ),
          ),
        ],
      ),
    );
  }
}

class _MusicCard extends StatelessWidget {
  final String trackName, artist, musicUrl;
  const _MusicCard({required this.trackName, required this.artist, required this.musicUrl});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: const Icon(Icons.music_note_rounded),
        title: Text(trackName),
        subtitle: Text(artist),
        trailing: const Icon(Icons.play_arrow_rounded),
        onTap: () => _launchUrl(musicUrl),
      ),
    );
  }
}

// Helper function to launch URLs safely
Future<void> _launchUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    // Could show a snackbar here if needed
    debugPrint('Could not launch $url');
  }
}