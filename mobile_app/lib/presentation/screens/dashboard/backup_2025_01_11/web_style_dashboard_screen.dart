import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/analysis_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard/hero_banner.dart';
import '../../widgets/dashboard/filterable_analyses_list.dart';
import '../progress/progress_screen.dart';
import '../analysis/analysis_results_screen.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

/// Web-Style Dashboard Screen
///
/// Modern dashboard matching the web application design with:
/// - Hero banner with welcome message
/// - Progress chart showing shot improvement over time
/// - Filterable analyses list with search and sort
/// - Responsive 2-column layout on tablets
/// - Pull-to-refresh functionality
///
/// Layout:
/// - Mobile (<600dp): Single column (hero, chart, list stacked)
/// - Tablet (600-900dp): 2 columns (chart left, list right)
/// - Desktop (>900dp): 2 columns with max width constraint
///
/// Usage:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (context) => WebStyleDashboardScreen()),
/// )
/// ```
///
/// @author Cricket Analysis Team
/// @version 2.0.0 - Matches web Dashboard.tsx
class WebStyleDashboardScreen extends StatefulWidget {
  const WebStyleDashboardScreen({super.key});

  @override
  State<WebStyleDashboardScreen> createState() => _WebStyleDashboardScreenState();
}

class _WebStyleDashboardScreenState extends State<WebStyleDashboardScreen> {
  bool _isLoadingAnalyses = false;
  bool _isLoadingProgress = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  /// Load dashboard data (only recent analyses needed)
  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoadingAnalyses = true;
      _isLoadingProgress = true;
    });

    try {
      final analysisProvider = Provider.of<AnalysisProvider>(context, listen: false);

      // Dashboard only needs recent analyses:
      // - Last 5 for mini chart
      // - ~20 for filterable list initial view
      // Fetch 20 to balance performance and functionality
      await analysisProvider.fetchAnalyses(limit: 20);

      setState(() => _isLoadingAnalyses = false);
    } catch (e) {
      debugPrint('❌ Dashboard: Error loading analyses: $e');

      // Show user-friendly error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load analyses. Please check your connection.'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _loadDashboardData,
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }

      setState(() => _isLoadingAnalyses = false);
    } finally {
      setState(() => _isLoadingProgress = false);
    }
  }

  /// Pull-to-refresh handler
  Future<void> _onRefresh() async {
    await _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final userName = user != null
        ? (user.firstName.isNotEmpty ? user.firstName : user.username)
        : 'Player';
    final screenWidth = MediaQuery.of(context).size.width;
    final isTabletOrLarger = screenWidth >= 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            // Hero Banner
            SliverToBoxAdapter(
              child: HeroBanner(userName: userName),
            ),

            // Main content (chart + list)
            isTabletOrLarger
                ? _buildTabletLayout()
                : _buildMobileLayout(),
          ],
        ),
      ),
    );
  }

  /// Mobile layout: Stacked vertically (chart above list)
  Widget _buildMobileLayout() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Chart Section
            _buildProgressChartSection(),
            const SizedBox(height: 24),

            // Recent Analyses Section
            _buildRecentAnalysesSection(),
          ],
        ),
      ),
    );
  }

  /// Tablet layout: 2 columns side by side
  Widget _buildTabletLayout() {
    return SliverPadding(
      padding: const EdgeInsets.all(24.0),
      sliver: SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column: Progress Chart
            Expanded(
              flex: 1,
              child: _buildProgressChartSection(),
            ),
            const SizedBox(width: 24),

            // Right column: Recent Analyses
            Expanded(
              flex: 1,
              child: _buildRecentAnalysesSection(),
            ),
          ],
        ),
      ),
    );
  }

  /// Progress Chart Section
  Widget _buildProgressChartSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress Tracking',
                  style: TextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProgressScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('View Details'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Embedded mini progress chart (simplified version)
            _buildMiniProgressChart(),
          ],
        ),
      ),
    );
  }

  /// Mini progress chart (simplified for dashboard)
  Widget _buildMiniProgressChart() {
    return Consumer<AnalysisProvider>(
      builder: (context, analysisProvider, _) {
        final analyses = analysisProvider.analyses;

        if (_isLoadingProgress && analyses.isEmpty) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        if (analyses.isEmpty) {
          return SizedBox(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.show_chart, size: 48, color: AppColors.textTertiary),
                  const SizedBox(height: 12),
                  Text(
                    'No progress data yet',
                    style: TextStyles.body1.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upload analyses to track progress',
                    style: TextStyles.body2.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
          );
        }

        // Show summary stats instead of full chart
        return _buildProgressSummary(analyses);
      },
    );
  }

  /// Progress summary with mini chart (last 5 analyses)
  Widget _buildProgressSummary(List analyses) {
    // Get last 5 completed analyses for mini chart
    final completed = analyses
        .where((a) => a.overallScore != null && a.overallScore! > 0)
        .toList()
        .reversed
        .take(5)
        .toList()
        .reversed
        .toList();

    final avgScore = completed.isNotEmpty
        ? completed.fold<double>(0, (sum, a) => sum + a.overallScore!) / completed.length
        : 0.0;
    final latestScore = completed.isNotEmpty ? completed.last.overallScore! : 0.0;
    final improvement = completed.length >= 2
        ? completed.last.overallScore! - completed.first.overallScore!
        : 0.0;

    return Column(
      children: [
        // Mini chart showing last 5 analyses
        if (completed.length >= 2) ...[
          Text(
            'Last ${completed.length} Analyses',
            style: TextStyles.body2.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: _buildMiniLineChart(completed),
          ),
          const SizedBox(height: 20),
        ],

        // Score overview stats
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatCard(
              label: 'Avg Score',
              value: avgScore.toStringAsFixed(0),
              color: AppColors.scoreGood,
              icon: Icons.trending_up,
            ),
            _buildStatCard(
              label: 'Latest',
              value: latestScore.toStringAsFixed(0),
              color: AppColors.getScoreColor(latestScore),
              icon: Icons.star,
            ),
            _buildStatCard(
              label: 'Change',
              value: '${improvement >= 0 ? "+" : ""}${improvement.toStringAsFixed(0)}',
              color: improvement >= 0 ? AppColors.success : AppColors.error,
              icon: improvement >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // CTA to view full progress screen
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProgressScreen()),
            );
          },
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('View detailed progress chart'),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward, size: 16),
            ],
          ),
        ),
      ],
    );
  }

  /// Build mini line chart for last 5 analyses
  Widget _buildMiniLineChart(List analyses) {
    // Create data points for chart
    final spots = <FlSpot>[];
    for (var i = 0; i < analyses.length; i++) {
      final score = analyses[i].overallScore ?? 0.0;
      spots.add(FlSpot(i.toDouble(), score));
    }

    // Calculate min/max for better scaling
    final scores = analyses.map((a) => a.overallScore ?? 0.0).toList();
    final minScore = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a < b ? a : b);
    final maxScore = scores.isEmpty ? 100.0 : scores.reduce((a, b) => a > b ? a : b);
    final yMin = (minScore - 10).clamp(0, 100);
    final yMax = (maxScore + 10).clamp(0, 100);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: TextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                );
              },
              interval: 20,
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < analyses.length) {
                  // Show analysis number
                  return Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '#${analyses.length - index}',
                      style: TextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        minX: 0,
        maxX: (analyses.length - 1).toDouble(),
        minY: yMin,
        maxY: yMax,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.primary,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  'Score: ${spot.y.toStringAsFixed(0)}',
                  TextStyles.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  /// Stat card widget
  Widget _buildStatCard({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyles.h2.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  /// Recent Analyses Section
  Widget _buildRecentAnalysesSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Text(
              'Recent Analyses',
              style: TextStyles.h2.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Filterable Analyses List
            SizedBox(
              height: 500, // Fixed height for scrollable list
              child: Consumer<AnalysisProvider>(
                builder: (context, analysisProvider, _) {
                  return FilterableAnalysesList(
                    analyses: analysisProvider.analyses,
                    isLoading: _isLoadingAnalyses,
                    onAnalysisTap: (analysis) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AnalysisResultsScreen(analysis: analysis),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
