import 'package:flutter/material.dart';

import '../../../data/progress_store.dart';
import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/learning_topic.dart';
import '../../theme/theme.dart';
import '../../widgets/section_heading.dart';
import '../roadmap/roadmap_screen.dart';

// The frame of the app: the open tab, and the bottom bar to switch tabs.
// Keeps the learner's progress and saves every change on the phone.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.loadTopics,
    required this.store,
    this.progress = const [],
  });

  final Future<List<LearningTopic>> Function() loadTopics;
  final ProgressStore store;
  final List<LearningProgress> progress; // where the learner starts

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  late List<LearningProgress> _progress = widget.progress;

  Future<void> _onProgress(List<LearningProgress> progress) async {
    setState(() => _progress = progress);
    try {
      await widget.store.save(progress);
    } catch (error, stackTrace) {
      // The next save writes the whole list again.
      debugPrint('Could not save the progress: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your progress.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      // Keeps every tab alive, so the roadmap stays where it was scrolled to.
      body: IndexedStack(
        index: _tab,
        children: [
          RoadmapScreen(
            loadTopics: widget.loadTopics,
            progress: _progress,
            onChanged: _onProgress,
          ),
          const Center(child: SectionHeading('Badges')),
          const Center(child: SectionHeading('Dashboard')),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.primaryLight,
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Colors.white),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events, color: Colors.white),
            label: 'Badges',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: Colors.white),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}
