import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../dashboard/modern_dashboard_screen.dart';
import '../analysis/analysis_upload_screen.dart';
import '../history/history_screen.dart';
import '../progress/progress_screen.dart';
import '../guide/technique_guide_screen.dart';
import '../../providers/auth_provider.dart';
import '../../providers/analysis_provider.dart';
import '../../widgets/player_stats_card.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Build screen on demand instead of keeping all in memory
  Widget _getCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return const ModernDashboardScreen();
      case 1:
        return const AnalysisUploadScreen();
      case 2:
        return const HistoryScreen();
      case 3:
        return const ProgressScreen();
      case 4:
        return const TechniqueGuideScreen();
      default:
        return const ModernDashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a Stack so we can overlay a global profile button in the top-right
      body: Stack(
        children: [
          // Build only the current screen - saves memory and allows proper disposal
          _getCurrentScreen(),
          // Global profile button (top-right)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12.0, top: 8.0),
                child: Material(
                  color: Colors.white,
                  elevation: 4,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pushNamed('/profile'),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.person_outline,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_a_photo_outlined),
            activeIcon: Icon(Icons.add_a_photo),
            label: 'Analyze',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_outlined),
            activeIcon: Icon(Icons.show_chart),
            label: 'Progress',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Guide',
          ),
          // Profile moved to header in dashboard; removed from bottom navigation
        ],
      ),
    );
  }
}

// Dashboard content without bottom nav (since MainScreen handles it)
class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  @override
  void initState() {
    super.initState();
    // Load analyses when dashboard opens
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final analysisProvider = Provider.of<AnalysisProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id;

  debugPrint('📊 Dashboard: Loading analyses...');
  debugPrint('📊 Dashboard: User ID from AuthProvider = $userId');
  debugPrint('📊 Dashboard: Calling fetchAnalyses with limit=20 (optimized for dashboard)');

      // Fetch recent analyses only (dashboard shows last 5 in chart + ~15 in list)
      // Reduced from 100 to 20 to prevent backend connection timeout
      await analysisProvider.fetchAnalyses(
        page: 1,
        limit: 20,
        userId: userId,
      );

  debugPrint('📊 Dashboard: fetchAnalyses completed');
  debugPrint('📊 Dashboard: Provider now has ${analysisProvider.analyses.length} analyses');
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final analysisProvider = Provider.of<AnalysisProvider>(context);
    final user = authProvider.currentUser;
    final stats = user?.playerStats;
    final analyses = analysisProvider.analyses;

  debugPrint('📊 Dashboard: Got ${analyses.length} analyses from provider');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await analysisProvider.refreshAnalyses();
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          children: [
            // Welcome Card
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withAlpha((0.8 * 255).round()),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                    BoxShadow(
                    color: Theme.of(context).primaryColor.withAlpha((0.3 * 255).round()),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome Back,',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withAlpha((0.9 * 255).round()),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.firstName ?? "User",
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sports_cricket,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ready to improve your batting technique?',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withAlpha((0.95 * 255).round()),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

          // Player Statistics Line Chart
          if (stats != null) ...[
            SkillProgressChart(
              playerStats: stats,
              analyses: analyses,
            ),
            const SizedBox(height: 24),
          ],

          // Quick Stats
          Padding(
            padding: const EdgeInsets.only(left: 4.0, bottom: 12.0),
            child: Text(
              'Quick Stats',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Total Analyses',
                  value: '${stats?.totalAnalyses ?? 0}',
                  icon: Icons.analytics,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Overall Rating',
                  value: stats != null ? stats.overallRating.toStringAsFixed(0) : '0',
                  icon: Icons.trending_up,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Playing Level',
                  value: stats?.playingLevel ?? 'N/A',
                  icon: Icons.emoji_events,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Improvement',
                  value: stats != null ? '${stats.improvementRate.toStringAsFixed(1)}%' : '0%',
                  icon: Icons.calendar_today,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed('/progress');
            },
            icon: const Icon(Icons.show_chart),
            label: const Text('Track Progress'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed('/technique-guide');
            },
            icon: const Icon(Icons.school),
            label: const Text('Technique Guide'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
