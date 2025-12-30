import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final historyProvider =
        Provider.of<HistoryProvider>(context, listen: false);
    // Reduced from 1000 to 30 for mobile optimization
    // Profile screen only shows recent activity summary
    await historyProvider.fetchHistory(limit: 30);
  }

  String _getInitials(String? firstName, String? lastName) {
    final first =
        firstName?.isNotEmpty == true ? firstName![0].toUpperCase() : '';
    final last = lastName?.isNotEmpty == true ? lastName![0].toUpperCase() : '';
    return first + last;
  }

  String _getFullName(String? firstName, String? lastName) {
    final parts = [firstName, lastName].where((s) => s?.isNotEmpty == true);
    return parts.isEmpty ? 'User' : parts.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, HistoryProvider>(
      builder: (context, authProvider, historyProvider, _) {
        final user = authProvider.currentUser;
        final analyses = historyProvider.history;
        final completedAnalyses = analyses
            .where((a) => a.overallScore != null && a.overallScore! > 0)
            .toList();

        // Calculate statistics
        final totalAnalyses = completedAnalyses.length;
        final avgScore = totalAnalyses > 0
            ? completedAnalyses.fold<double>(
                    0, (sum, a) => sum + (a.overallScore ?? 0)) /
                totalAnalyses
            : 0.0;
        final bestScore = totalAnalyses > 0
            ? completedAnalyses
                .map((a) => a.overallScore ?? 0)
                .reduce((a, b) => a > b ? a : b)
            : 0.0;

        // Calculate active days
        final uniqueDays = analyses.map((a) {
          final date = a.createdAt;
          return DateTime(date.year, date.month, date.day);
        }).toSet();
        final activeDays = uniqueDays.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  // Navigate to settings
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Profile Header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Theme.of(context)
                              .primaryColor
                              .withAlpha((0.1 * 255).round()),
                          child: Text(
                            _getInitials(user?.firstName, user?.lastName),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _getFullName(user?.firstName, user?.lastName),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'No email',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            // Edit profile
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Profile'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Stats Overview
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Total',
                        value: totalAnalyses.toString(),
                        subtitle: 'Analyses',
                        icon: Icons.analytics,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Avg',
                        value: avgScore.toStringAsFixed(0),
                        subtitle: 'Score',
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
                        title: 'Best',
                        value: bestScore.toStringAsFixed(0),
                        subtitle: 'Score',
                        icon: Icons.stars,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Active',
                        value: activeDays.toString(),
                        subtitle: 'Days',
                        icon: Icons.calendar_today,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Activity Calendar
                Text(
                  'Activity Calendar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _ActivityCalendarCard(analyses: analyses),
                const SizedBox(height: 24),

                // Recent Achievements
                Text(
                  'Recent Achievements',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _buildAchievements(
                    totalAnalyses, bestScore, activeDays, completedAnalyses),
                const SizedBox(height: 24),

                // Logout Button
                OutlinedButton.icon(
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAchievements(int totalAnalyses, double bestScore, int activeDays,
      List completedAnalyses) {
    final achievements = <Widget>[];

    // First Analysis Achievement
    if (totalAnalyses >= 1) {
      final firstAnalysis =
          completedAnalyses.isNotEmpty ? completedAnalyses.last : null;
      achievements.add(_AchievementCard(
        title: 'First Analysis',
        description: 'Completed your first technique analysis',
        icon: Icons.star,
        color: Colors.amber,
        date: firstAnalysis != null
            ? _formatAchievementDate(firstAnalysis.createdAt)
            : 'Recently',
      ));
    }

    // Score Master Achievement
    if (bestScore >= 90) {
      final highScoreAnalysis =
          completedAnalyses.where((a) => (a.overallScore ?? 0) >= 90).toList();
      final date = highScoreAnalysis.isNotEmpty
          ? highScoreAnalysis.first.createdAt
          : DateTime.now();
      achievements.add(const SizedBox(height: 8));
      achievements.add(_AchievementCard(
        title: 'Score Master',
        description: 'Achieved score above 90',
        icon: Icons.emoji_events,
        color: Colors.orange,
        date: _formatAchievementDate(date),
      ));
    }

    // Consistent Player Achievement
    if (activeDays >= 7) {
      achievements.add(const SizedBox(height: 8));
      achievements.add(_AchievementCard(
        title: 'Consistent Player',
        description: 'Practiced for $activeDays days',
        icon: Icons.verified,
        color: Colors.blue,
        date: _formatAchievementDate(DateTime.now()),
      ));
    }

    // Milestone achievements
    if (totalAnalyses >= 10) {
      achievements.add(const SizedBox(height: 8));
      achievements.add(_AchievementCard(
        title: 'Dedicated Analyst',
        description: 'Completed $totalAnalyses analyses',
        icon: Icons.trending_up,
        color: Colors.green,
        date: 'Ongoing',
      ));
    }

    if (achievements.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(
            child: Text(
              'Complete analyses to unlock achievements',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Column(children: achievements);
  }

  String _formatAchievementDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30)
      return '${(diff.inDays / 7).floor()} week${(diff.inDays / 7).floor() > 1 ? "s" : ""} ago';
    return '${date.month}/${date.day}/${date.year}';
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              '$title $subtitle',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCalendarCard extends StatelessWidget {
  final List analyses;

  const _ActivityCalendarCard({required this.analyses});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    // Create activity map for the current month
    final activityDates = <DateTime>{};
    for (final analysis in analyses) {
      if (analysis.createdAt.year == now.year &&
          analysis.createdAt.month == now.month) {
        activityDates.add(DateTime(
          analysis.createdAt.year,
          analysis.createdAt.month,
          analysis.createdAt.day,
        ));
      }
    }

    final monthName = _getMonthName(now.month);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$monthName ${now.year}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Weekday headers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                  .map((day) => SizedBox(
                        width: 32,
                        child: Text(
                          day,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            // Calendar grid
            ..._buildCalendarWeeks(context, currentMonth, activityDates),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month];
  }

  List<Widget> _buildCalendarWeeks(
      BuildContext context, DateTime month, Set<DateTime> activityDates) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
    final startingWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0

    final weeks = <Widget>[];
    var currentDay = 1 - startingWeekday;

    while (currentDay <= lastDayOfMonth.day) {
      final week = <Widget>[];
      for (var i = 0; i < 7; i++) {
        if (currentDay < 1 || currentDay > lastDayOfMonth.day) {
          week.add(const SizedBox(width: 32, height: 32));
        } else {
          final date = DateTime(month.year, month.month, currentDay);
          final hasActivity = activityDates.contains(date);
          week.add(Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: hasActivity
                  ? Theme.of(context)
                      .primaryColor
                      .withAlpha((0.3 * 255).round())
                  : Colors.grey.withAlpha((0.1 * 255).round()),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                '$currentDay',
                style: TextStyle(
                  fontSize: 12,
                  color: hasActivity
                      ? Theme.of(context).primaryColor
                      : Colors.grey,
                ),
              ),
            ),
          ));
        }
        currentDay++;
      }
      weeks.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: week,
        ),
      ));
    }

    return weeks;
  }
}

class _AchievementCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String date;

  const _AchievementCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha((0.2 * 255).round()),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: Text(
          date,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
      ),
    );
  }
}
