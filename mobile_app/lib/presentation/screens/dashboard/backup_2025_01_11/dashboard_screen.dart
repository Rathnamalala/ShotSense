import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import '../../providers/analysis_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/services/analytics_service.dart';
import '../../widgets/player_stats_card.dart';
import '../../../core/constants/app_content.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();
  Map<String, dynamic>? _stats;
  Map<String, dynamic>? _shotTypeBreakdown;
  bool _isLoadingStats = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoadingStats = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id?.toString();

      final stats = await _analyticsService.getStatistics(userId: userId);
      final shotBreakdown = await _analyticsService.getShotTypeBreakdown();

      setState(() {
        _stats = stats;
        _shotTypeBreakdown = shotBreakdown;
        _isLoadingStats = false;
      });
    } catch (e) {
      setState(() => _isLoadingStats = false);
      debugPrint('Error loading dashboard data: $e');
    }
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      _loadDashboardData(),
      Provider.of<AnalysisProvider>(context, listen: false).refreshAnalyses(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final analysisProvider = Provider.of<AnalysisProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            // Professional Gradient Header
            SliverAppBar(
              expandedHeight: 200.0,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Performance Dashboard',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 3.0,
                        color: Color.fromARGB(100, 0, 0, 0),
                      ),
                    ],
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1B5E20), // Cricket green dark
                        const Color(0xFF2E7D32), // Cricket green
                        const Color(0xFF43A047), // Cricket green light
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Decorative cricket ball pattern
                      Positioned(
                        right: -30,
                        top: 20,
                        child: Opacity(
                          opacity: 0.1,
                          child: Icon(
                            Icons.sports_cricket,
                            size: 150,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // User info overlay
                      Positioned(
                        bottom: 60,
                        left: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back, ${user?.firstName ?? 'User'}!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your batting analytics',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Total analyses badge
                      if (_stats != null)
                        Positioned(
                          bottom: 60,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.analytics,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_stats!['totalAnalyses'] ?? 0} analyses',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {
                    // TODO: Navigate to notifications
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () {
                    // TODO: Navigate to profile
                  },
                ),
              ],
            ),

            // Dashboard Content
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

            // Image Carousel with Marketing Slides
            const _MarketingCarousel(),
            const SizedBox(height: 24),

            // Player Statistics from User Profile
            if (user?.playerStats != null) ...[
              _SectionHeader(
                title: 'Your Statistics',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 12),
              PlayerStatsCard(playerStats: user!.playerStats!),
              const SizedBox(height: 16),
              SkillProgressChart(playerStats: user.playerStats!),
              const SizedBox(height: 24),
            ],

            // Performance Overview Section
            _SectionHeader(
              title: 'Performance Overview',
              icon: Icons.insights,
              onViewAll: () {
                // TODO: Navigate to detailed stats
              },
            ),
            const SizedBox(height: 12),
            _isLoadingStats
                ? const Center(child: CircularProgressIndicator())
                : _PerformanceOverviewCard(stats: _stats),
            const SizedBox(height: 24),

            // Quick Stats Grid
            Text(
              'Quick Stats',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _QuickStatsGrid(stats: _stats),
            const SizedBox(height: 24),

            // Shot Progress Chart
            _SectionHeader(
              title: 'Progress Chart',
              icon: Icons.show_chart,
            ),
            const SizedBox(height: 12),
            _ShotProgressChart(analyses: analysisProvider.analyses),
            const SizedBox(height: 24),

            // Session Analytics
            _SectionHeader(
              title: 'Session Analytics',
              icon: Icons.analytics_outlined,
            ),
            const SizedBox(height: 12),
            _SessionAnalytics(stats: _stats),
            const SizedBox(height: 24),

            // Technique Insights
            _SectionHeader(
              title: 'Technique Insights',
              icon: Icons.lightbulb_outline,
            ),
            const SizedBox(height: 12),
            _TechniqueInsights(
              shotBreakdown: _shotTypeBreakdown,
              analyses: analysisProvider.analyses,
            ),
            const SizedBox(height: 24),

            // Shot Distribution Chart
            if (_shotTypeBreakdown != null && _shotTypeBreakdown!.isNotEmpty) ...[
              _SectionHeader(
                title: 'Shot Distribution',
                icon: Icons.pie_chart,
              ),
              const SizedBox(height: 12),
              _ShotDistributionChart(shotBreakdown: _shotTypeBreakdown!),
              const SizedBox(height: 24),
            ],

            // Shot Type Performance Cards
            _SectionHeader(
              title: 'Shot Type Performance',
              icon: Icons.sports_cricket,
            ),
            const SizedBox(height: 12),
            _ShotTypePerformanceCards(shotBreakdown: _shotTypeBreakdown),
            const SizedBox(height: 24),

            // Recent Activity Feed
            _SectionHeader(
              title: 'Recent Activity',
              icon: Icons.history,
              onViewAll: () {
                // TODO: Navigate to history
              },
            ),
            const SizedBox(height: 12),
            _RecentActivityFeed(analyses: analysisProvider.analyses),
            const SizedBox(height: 24),

            // AI Insights Widget
            if (_stats != null && _stats!['aiInsights'] != null) ...[
              _SectionHeader(
                title: 'AI Insights',
                icon: Icons.psychology,
              ),
              const SizedBox(height: 12),
              _AIInsightsWidget(insights: _stats!['aiInsights']),
              const SizedBox(height: 24),
            ],

            // Peer Comparison Widget
            if (_stats != null && _stats!['peerComparison'] != null) ...[
              _SectionHeader(
                title: 'Peer Comparison',
                icon: Icons.people,
              ),
              const SizedBox(height: 12),
              _PeerComparisonWidget(comparison: _stats!['peerComparison']),
              const SizedBox(height: 24),
            ],

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _QuickActionsSection(),
            const SizedBox(height: 24),
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Analyze',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        onTap: (index) {
          // TODO: Navigate to respective screens
        },
      ),
    );
  }
}

// Section Header Widget
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onViewAll;

  const _SectionHeader({
    required this.title,
    required this.icon,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 24, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: const Text('View All'),
          ),
      ],
    );
  }
}

// Welcome Card Widget
class _WelcomeCard extends StatelessWidget {
  final String userName;

  const _WelcomeCard({required this.userName});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    String greeting = 'Good Morning';
    if (hour >= 12 && hour < 17) greeting = 'Good Afternoon';
    if (hour >= 17) greeting = 'Good Evening';

    return Card(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.7),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting, $userName!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ready to improve your batting technique?',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// Performance Overview Card
class _PerformanceOverviewCard extends StatelessWidget {
  final Map<String, dynamic>? stats;

  const _PerformanceOverviewCard({this.stats});

  @override
  Widget build(BuildContext context) {
    final avgScore = stats?['averageScore']?.toDouble() ?? 0.0;
    final improvement = stats?['improvementPercentage']?.toDouble() ?? 0.0;
    final trend = improvement >= 0 ? 'up' : 'down';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _PerformanceMetric(
                  label: 'Avg Score',
                  value: avgScore.toStringAsFixed(1),
                  trend: trend,
                  trendValue: '${improvement.abs().toStringAsFixed(1)}%',
                ),
                _PerformanceMetric(
                  label: 'Total Sessions',
                  value: '${stats?['totalAnalyses'] ?? 0}',
                ),
                _PerformanceMetric(
                  label: 'This Week',
                  value: '${stats?['weeklyCount'] ?? 0}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PerformanceMetric extends StatelessWidget {
  final String label;
  final String value;
  final String? trend;
  final String? trendValue;

  const _PerformanceMetric({
    required this.label,
    required this.value,
    this.trend,
    this.trendValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
        if (trend != null && trendValue != null) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                trend == 'up' ? Icons.trending_up : Icons.trending_down,
                size: 16,
                color: trend == 'up' ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                trendValue!,
                style: TextStyle(
                  fontSize: 12,
                  color: trend == 'up' ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// Quick Stats Grid
class _QuickStatsGrid extends StatelessWidget {
  final Map<String, dynamic>? stats;

  const _QuickStatsGrid({this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total Analyses',
                value: '${stats?['totalAnalyses'] ?? 0}',
                icon: Icons.analytics,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Avg Score',
                value: (stats?['averageScore'] ?? 0).toStringAsFixed(1),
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
                title: 'Best Score',
                value: '${stats?['bestScore'] ?? 0}',
                icon: Icons.emoji_events,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'This Week',
                value: '${stats?['weeklyCount'] ?? 0}',
                icon: Icons.calendar_today,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// Shot Distribution Chart
class _ShotDistributionChart extends StatelessWidget {
  final Map<String, dynamic> shotBreakdown;

  const _ShotDistributionChart({required this.shotBreakdown});

  @override
  Widget build(BuildContext context) {
    final sections = shotBreakdown.entries.map((entry) {
      final colors = [
        Colors.blue,
        Colors.green,
        Colors.orange,
        Colors.purple,
        Colors.red,
        Colors.teal,
      ];
      final index = shotBreakdown.keys.toList().indexOf(entry.key);
      final color = colors[index % colors.length];

      return PieChartSectionData(
        value: entry.value.toDouble(),
        title: '${entry.value}%',
        color: color,
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: shotBreakdown.entries.map((entry) {
                final colors = [
                  Colors.blue,
                  Colors.green,
                  Colors.orange,
                  Colors.purple,
                  Colors.red,
                  Colors.teal,
                ];
                final index = shotBreakdown.keys.toList().indexOf(entry.key);
                final color = colors[index % colors.length];

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry.key,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// Shot Type Performance Cards
class _ShotTypePerformanceCards extends StatelessWidget {
  final Map<String, dynamic>? shotBreakdown;

  const _ShotTypePerformanceCards({this.shotBreakdown});

  @override
  Widget build(BuildContext context) {
    if (shotBreakdown == null || shotBreakdown!.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Text(
              'No shot data available yet',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: shotBreakdown!.entries.map((entry) {
        return _ShotTypeCard(
          shotType: entry.key,
          count: entry.value,
        );
      }).toList(),
    );
  }
}

class _ShotTypeCard extends StatelessWidget {
  final String shotType;
  final int count;

  const _ShotTypeCard({
    required this.shotType,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
          child: Icon(
            Icons.sports_cricket,
            color: Theme.of(context).primaryColor,
          ),
        ),
        title: Text(shotType),
        subtitle: Text('$count analyses'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // TODO: Navigate to shot type details
        },
      ),
    );
  }
}

// Recent Activity Feed
class _RecentActivityFeed extends StatelessWidget {
  final List analyses;

  const _RecentActivityFeed({required this.analyses});

  @override
  Widget build(BuildContext context) {
    if (analyses.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.history,
                  size: 48,
                  color: Colors.grey.withOpacity(0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'No recent activity',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final recentAnalyses = analyses.take(5).toList();

    return Column(
      children: recentAnalyses.map((analysis) {
        return _ActivityCard(
          title: analysis.title ?? 'Analysis',
          shotType: analysis.shotType ?? 'Unknown',
          score: analysis.overallScore ?? 0,
          date: analysis.createdAt,
          onTap: () {
            // TODO: Navigate to analysis details
          },
        );
      }).toList(),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final String title;
  final String shotType;
  final int score;
  final DateTime? date;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.title,
    required this.shotType,
    required this.score,
    this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _getScoreColor(score).withOpacity(0.2),
          child: Text(
            '$score',
            style: TextStyle(
              color: _getScoreColor(score),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(shotType),
        subtitle: Text(title),
        trailing: Text(
          _formatDate(date),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}

// AI Insights Widget
class _AIInsightsWidget extends StatelessWidget {
  final Map<String, dynamic> insights;

  const _AIInsightsWidget({required this.insights});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.purple.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  'AI Coach Says',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              insights['message'] ?? 'Keep practicing to improve your technique!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// Peer Comparison Widget
class _PeerComparisonWidget extends StatelessWidget {
  final Map<String, dynamic> comparison;

  const _PeerComparisonWidget({required this.comparison});

  @override
  Widget build(BuildContext context) {
    final yourScore = comparison['yourScore']?.toDouble() ?? 0.0;
    final avgScore = comparison['averageScore']?.toDouble() ?? 0.0;
    final percentile = comparison['percentile'] ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      yourScore.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your Score',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      avgScore.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Peer Average',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '$percentile%',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Percentile',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Quick Actions Section
class _QuickActionsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Navigate to analysis upload
          },
          icon: const Icon(Icons.add_a_photo),
          label: const Text('New Analysis'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO: Navigate to history
                },
                icon: const Icon(Icons.history),
                label: const Text('History'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO: Navigate to progress
                },
                icon: const Icon(Icons.show_chart),
                label: const Text('Progress'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Technique Insights Widget
class _TechniqueInsights extends StatelessWidget {
  final Map<String, dynamic>? shotBreakdown;
  final List analyses;

  const _TechniqueInsights({
    this.shotBreakdown,
    required this.analyses,
  });

  @override
  Widget build(BuildContext context) {
    if (analyses.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 48,
                  color: Colors.grey.withOpacity(0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'Complete sessions to get insights',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Calculate best and worst shot types
    Map<String, List<int>> shotScores = {};
    for (var analysis in analyses) {
      final shotType = analysis.shotType ?? 'Unknown';
      final score = analysis.overallScore ?? 0;
      shotScores[shotType] = [...(shotScores[shotType] ?? []), score];
    }

    List<MapEntry<String, double>> avgScores = shotScores.entries.map((entry) {
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      return MapEntry(entry.key, avg);
    }).toList();

    avgScores.sort((a, b) => b.value.compareTo(a.value));

    final bestShot = avgScores.isNotEmpty ? avgScores.first : null;
    final worstShot = avgScores.isNotEmpty ? avgScores.last : null;

    return Column(
      children: [
        if (bestShot != null)
          Card(
            color: Colors.green.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.emoji_events,
                      color: Colors.green,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Strongest Shot',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bestShot.key,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        bestShot.value.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                      ),
                      Text(
                        'avg score',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (worstShot != null && avgScores.length > 1) ...[
          const SizedBox(height: 12),
          Card(
            color: Colors.orange.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.flag,
                      color: Colors.orange,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Needs Improvement',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          worstShot.key,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange.shade700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        worstShot.value.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade700,
                            ),
                      ),
                      Text(
                        'avg score',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Session Analytics Widget
class _SessionAnalytics extends StatelessWidget {
  final Map<String, dynamic>? stats;

  const _SessionAnalytics({this.stats});

  @override
  Widget build(BuildContext context) {
    final totalSessions = stats?['totalAnalyses'] ?? 0;
    final avgScore = stats?['averageScore']?.toDouble() ?? 0.0;
    final bestScore = stats?['bestScore'] ?? 0;
    final improvement = stats?['improvementPercentage']?.toDouble() ?? 0.0;
    final weeklyCount = stats?['weeklyCount'] ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _AnalyticsItem(
                    icon: Icons.fitness_center,
                    label: 'Total Sessions',
                    value: totalSessions.toString(),
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AnalyticsItem(
                    icon: Icons.trending_up,
                    label: 'Improvement',
                    value: '${improvement.toStringAsFixed(1)}%',
                    color: improvement >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _AnalyticsItem(
                    icon: Icons.timeline,
                    label: 'Average Score',
                    value: avgScore.toStringAsFixed(1),
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AnalyticsItem(
                    icon: Icons.emoji_events,
                    label: 'Best Score',
                    value: bestScore.toString(),
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'This Week',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$weeklyCount sessions',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _AnalyticsItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }
}

// Shot Progress Chart Widget
class _ShotProgressChart extends StatelessWidget {
  final List analyses;

  const _ShotProgressChart({required this.analyses});

  @override
  Widget build(BuildContext context) {
    if (analyses.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Text(
              'No progress data available yet',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ),
        ),
      );
    }

    // Take last 7 analyses for the chart
    final recentAnalyses = analyses.take(7).toList().reversed.toList();
    final maxScore = 100.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 Sessions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 20,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          if (value.toInt() >= 0 &&
                              value.toInt() < recentAnalyses.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                '${value.toInt() + 1}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 20,
                        reservedSize: 40,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey.withOpacity(0.2),
                        width: 1,
                      ),
                      left: BorderSide(
                        color: Colors.grey.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                  ),
                  minX: 0,
                  maxX: (recentAnalyses.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxScore,
                  lineBarsData: [
                    LineChartBarData(
                      spots: recentAnalyses.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          (entry.value.overallScore ?? 0).toDouble(),
                        );
                      }).toList(),
                      isCurved: true,
                      color: Theme.of(context).primaryColor,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: Theme.of(context).primaryColor,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                        return touchedBarSpots.map((barSpot) {
                          final analysis =
                              recentAnalyses[barSpot.x.toInt()];
                          return LineTooltipItem(
                            '${analysis.shotType ?? "Shot"}\n',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text: 'Score: ${barSpot.y.toInt()}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Marketing Carousel Widget
class _MarketingCarousel extends StatefulWidget {
  const _MarketingCarousel();

  @override
  State<_MarketingCarousel> createState() => _MarketingCarouselState();
}

class _MarketingCarouselState extends State<_MarketingCarousel> {
  int _currentSlide = 0;
  Timer? _autoPlayTimer;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentSlide < AppContent.marketingSlides.length - 1) {
        _currentSlide++;
      } else {
        _currentSlide = 0;
      }
      _pageController.animateToPage(
        _currentSlide,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentSlide = index);
            },
            itemCount: AppContent.marketingSlides.length,
            itemBuilder: (context, index) {
              final slide = AppContent.marketingSlides[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      slide['color'],
                      slide['color'].withOpacity(0.7),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: slide['color'].withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Decorative icon
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Opacity(
                        opacity: 0.2,
                        child: Icon(
                          slide['icon'],
                          size: 120,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            slide['icon'],
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            slide['title'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            slide['subtitle'],
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Carousel Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            AppContent.marketingSlides.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentSlide == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentSlide == index
                    ? Theme.of(context).primaryColor
                    : Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
