import 'package:flutter/material.dart';

import '../../../model/learning/learning_progress.dart';
import '../../../model/learning/learning_topic.dart';
import '../../theme/theme.dart';
import '../../widgets/section_heading.dart';
import '../roadmap/roadmap_screen.dart';

// The frame of the app: the open tab, and the bottom bar to switch tabs.
// Keeps the learner's progress while the app is open.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.loadTopics});

  final Future<List<LearningTopic>> Function() loadTopics;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  List<LearningProgress> _progress = const [];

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
            onChanged: (progress) => setState(() => _progress = progress),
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
