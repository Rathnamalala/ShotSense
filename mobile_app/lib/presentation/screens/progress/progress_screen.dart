import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/analysis_history_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/analysis_model.dart';
import '../../../core/theme/app_colors.dart';

/// Enhanced Progress Screen matching web design
/// Features: Time range selector, multi-shot line chart, summary cards, shot distribution
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _timeRange = 'daily'; // 'daily', 'weekly', 'monthly'
  Set<String> _selectedShots = {}; // Track selected shot types for chart
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final historyProvider = Provider.of<AnalysisHistoryProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id;
      // Load 200 analyses for comprehensive progress tracking (matches web)
      await historyProvider.fetchAnalyses(forceRefresh: true, userId: userId);

      // Auto-select all shot types on first load
      if (_selectedShots.isEmpty) {
        final shotTypes = _getUniqueShotTypes(historyProvider.analyses);
        setState(() {
          _selectedShots = shotTypes.toSet();
        });
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Progress Tracking'),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<AnalysisHistoryProvider>(
        builder: (context, historyProvider, _) {
          if (_isLoading && historyProvider.analyses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final analyses = historyProvider.analyses
              .where((a) => a.isCompleted && a.overallScore != null && a.overallScore! > 0)
              .toList();

          if (analyses.isEmpty) {
            return _buildEmptyState();
          }

          final shotTypes = _getUniqueShotTypes(analyses);

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Overview Summary Cards
                _buildOverviewCard(analyses),
                const SizedBox(height: 16),

                // Main Progress Chart
                _buildProgressChartCard(analyses, shotTypes),
                const SizedBox(height: 16),

                // Shot Distribution Pie Chart
                _buildShotDistributionCard(analyses),
                const SizedBox(height: 16),

                // Shot Performance Summary Cards
                _buildShotSummaryCards(analyses, shotTypes),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 80,
              color: Colors.grey.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Progress Data Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Complete a few analyses to see your improvement over time',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to analysis upload tab
                Navigator.of(context).pushNamed('/analysis');
              },
              icon: const Icon(Icons.add_a_photo),
              label: const Text('Start Analyzing'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(List<AnalysisModel> analyses) {
    final avgScore = _calculateAverageScore(analyses);
    final bestScore = _calculateBestScore(analyses);
    final improvement = _calculateImprovement(analyses);
    final totalCount = analyses.length;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights, color: Theme.of(context).primaryColor, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Your Progress Overview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.trending_up,
                    label: 'Avg Score',
                    value: avgScore.toStringAsFixed(1),
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.star,
                    label: 'Best Score',
                    value: bestScore.toStringAsFixed(0),
                    color: Colors.amber[700]!,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: improvement >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    label: 'Improvement',
                    value: '${improvement >= 0 ? '+' : ''}${improvement.toStringAsFixed(0)}',
                    color: improvement >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.analytics,
                    label: 'Total',
                    value: '$totalCount',
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressChartCard(List<AnalysisModel> analyses, List<String> shotTypes) {
    final chartData = _transformChartData(analyses);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const Text(
              'Shot Progress Tracking',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Time Range Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTimeRangeChip('Daily', 'daily'),
                const SizedBox(width: 8),
                _buildTimeRangeChip('Weekly', 'weekly'),
                const SizedBox(width: 8),
                _buildTimeRangeChip('Monthly', 'monthly'),
              ],
            ),
            const SizedBox(height: 16),

            // Shot Type Toggles
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: shotTypes.map((shotType) {
                final isSelected = _selectedShots.contains(shotType);
                final color = AppColors.getShotTypeColor(shotType);

                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedShots.remove(shotType);
                      } else {
                        _selectedShots.add(shotType);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withValues(alpha: 0.15) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? color : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          shotType,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? color : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Chart
            if (_selectedShots.isEmpty)
              Container(
                height: 250,
                alignment: Alignment.center,
                child: Text(
                  'Select at least one shot type to view progress',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              )
            else
              SizedBox(
                height: 300, // Fixed height for better consistency
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 16, bottom: 8, left: 4),
                  child: BarChart(_buildBarChartData(chartData)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeRangeChip(String label, String value) {
    final isSelected = _timeRange == value;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _timeRange = value;
        });
      },
      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
      ),
    );
  }

  Widget _buildShotDistributionCard(List<AnalysisModel> analyses) {
    final distribution = _calculateShotDistribution(analyses);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shot Distribution',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Pie chart and legend with better layout
            SizedBox(
              height: 220, // Fixed height to prevent overflow
              child: Row(
                children: [
                  // Pie Chart
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: PieChart(_buildPieChartData(distribution)),
                    ),
                  ),

                  // Legend
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: distribution.entries.map((entry) {
                          final percentage = (entry.value / analyses.length * 100).toStringAsFixed(1);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppColors.getShotTypeColor(entry.key),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '$percentage%',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShotSummaryCards(List<AnalysisModel> analyses, List<String> shotTypes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shot Performance Summary',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        ...shotTypes.map((shotType) {
          final shotAnalyses = analyses
              .where((a) => a.shotClassification?.predictedShot == shotType)
              .toList();

          if (shotAnalyses.isEmpty) return const SizedBox.shrink();

          final avgScore = _calculateAverageScore(shotAnalyses);
          final bestScore = _calculateBestScore(shotAnalyses);
          final trend = _calculateTrendForShot(shotAnalyses);
          final color = AppColors.getShotTypeColor(shotType);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey[200]!),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        shotType,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      _buildTrendIndicator(trend),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildMiniStat('Avg', avgScore.toStringAsFixed(1), color),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMiniStat('Best', bestScore.toStringAsFixed(0), color),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMiniStat('Count', '${shotAnalyses.length}', color),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendIndicator(double trend) {
    IconData icon;
    Color color;
    String label;

    if (trend > 5) {
      icon = Icons.trending_up;
      color = Colors.green;
      label = 'Improving';
    } else if (trend < -5) {
      icon = Icons.trending_down;
      color = Colors.red;
      label = 'Declining';
    } else {
      icon = Icons.trending_flat;
      color = Colors.grey;
      label = 'Stable';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Data Transformation & Chart Building

  Map<String, Map<String, List<double>>> _transformChartData(List<AnalysisModel> analyses) {
    final shotData = <String, Map<String, List<double>>>{};

    for (final analysis in analyses) {
      if (analysis.overallScore == null || analysis.overallScore! == 0) continue;

      final shotType = analysis.shotClassification?.predictedShot;
      if (shotType == null || !_selectedShots.contains(shotType)) continue;

      final score = analysis.overallScore!;
      final date = analysis.createdAt;

      final dateKey = _formatDateKey(date);

      shotData[shotType] ??= {};
      shotData[shotType]![dateKey] ??= [];
      shotData[shotType]![dateKey]!.add(score);
    }

    return shotData;
  }

  String _formatDateKey(DateTime date) {
    switch (_timeRange) {
      case 'weekly':
        final weekStart = date.subtract(Duration(days: date.weekday - 1));
        return DateFormat('MMM d').format(weekStart);
      case 'monthly':
        return DateFormat('MMM yyyy').format(date);
      case 'daily':
      default:
        return DateFormat('MMM d').format(date);
    }
  }

  BarChartData _buildBarChartData(Map<String, Map<String, List<double>>> shotData) {
    final allDates = <String>{};
    for (final shots in shotData.values) {
      allDates.addAll(shots.keys);
    }
    final sortedDates = allDates.toList()..sort();

    // Limit to last 8 data points for better bar spacing on mobile
    final displayDates = sortedDates.length > 8
        ? sortedDates.sublist(sortedDates.length - 8)
        : sortedDates;

    if (displayDates.isEmpty) {
      return BarChartData();
    }

    final shotTypes = shotData.keys.toList();
    final barGroups = <BarChartGroupData>[];

    for (var i = 0; i < displayDates.length; i++) {
      final date = displayDates[i];
      final barRods = <BarChartRodData>[];

      for (var j = 0; j < shotTypes.length; j++) {
        final shotType = shotTypes[j];
        final dateScores = shotData[shotType]!;
        final scores = dateScores[date] ?? [];
        final avgScore = scores.isNotEmpty
            ? scores.reduce((a, b) => a + b) / scores.length
            : 0.0;

        if (avgScore > 0) {
          final color = AppColors.getShotTypeColor(shotType);
          barRods.add(
            BarChartRodData(
              toY: avgScore,
              color: color,
              width: 12, // Bar width
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 100,
                color: Colors.grey.withValues(alpha: 0.1),
              ),
            ),
          );
        }
      }

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: barRods,
          barsSpace: 4, // Space between bars in same group
        ),
      );
    }

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: 100,
      minY: 0,
      groupsSpace: 20, // Space between groups
      barGroups: barGroups,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => FlLine(
          color: Colors.grey.withValues(alpha: 0.2),
          strokeWidth: 1,
        ),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= displayDates.length) {
                return const SizedBox();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  displayDates[index],
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            },
            reservedSize: 32,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              // Show 0, 50, 100
              if (value == 0 || value == 50 || value == 100) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
            interval: 10,
            reservedSize: 32,
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final shotType = shotTypes[rodIndex];
            return BarTooltipItem(
              '$shotType\n${rod.toY.toStringAsFixed(1)}',
              TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            );
          },
        ),
      ),
    );
  }

  PieChartData _buildPieChartData(Map<String, int> distribution) {
    final sections = distribution.entries.map((entry) {
      final color = AppColors.getShotTypeColor(entry.key);
      return PieChartSectionData(
        value: entry.value.toDouble(),
        color: color,
        radius: 60, // Optimized for mobile screens
        showTitle: false,
        borderSide: const BorderSide(
          color: Colors.white,
          width: 2,
        ),
      );
    }).toList();

    return PieChartData(
      sections: sections,
      sectionsSpace: 2,
      centerSpaceRadius: 35, // Better proportions for mobile
      borderData: FlBorderData(show: false),
    );
  }

  // Calculation Helpers

  List<String> _getUniqueShotTypes(List<AnalysisModel> analyses) {
    final types = analyses
        .where((a) => a.shotClassification?.predictedShot != null)
        .map((a) => a.shotClassification!.predictedShot)
        .toSet()
        .toList();
    types.sort();
    return types;
  }

  double _calculateAverageScore(List<AnalysisModel> analyses) {
    if (analyses.isEmpty) return 0;
    final total = analyses.fold<double>(0, (sum, a) => sum + (a.overallScore ?? 0));
    return total / analyses.length;
  }

  double _calculateBestScore(List<AnalysisModel> analyses) {
    if (analyses.isEmpty) return 0;
    return analyses.map((a) => a.overallScore ?? 0).reduce((a, b) => a > b ? a : b);
  }

  double _calculateImprovement(List<AnalysisModel> analyses) {
    if (analyses.length < 2) return 0;

    // Compare recent 5 vs first 5
    final recentCount = analyses.length >= 5 ? 5 : analyses.length;
    final recent = analyses.sublist(analyses.length - recentCount);
    final recentAvg = _calculateAverageScore(recent);

    final firstCount = analyses.length >= 5 ? 5 : analyses.length;
    final first = analyses.sublist(0, firstCount);
    final firstAvg = _calculateAverageScore(first);

    return recentAvg - firstAvg;
  }

  double _calculateTrendForShot(List<AnalysisModel> analyses) {
    if (analyses.length < 2) return 0;

    final recent = analyses.length >= 5 ? analyses.sublist(analyses.length - 5) : analyses;
    final first = analyses.length >= 5 ? analyses.sublist(0, 5) : analyses;

    final recentAvg = _calculateAverageScore(recent);
    final firstAvg = _calculateAverageScore(first);

    return recentAvg - firstAvg;
  }

  Map<String, int> _calculateShotDistribution(List<AnalysisModel> analyses) {
    final distribution = <String, int>{};

    for (final analysis in analyses) {
      final shotType = analysis.shotClassification?.predictedShot;
      if (shotType != null) {
        distribution[shotType] = (distribution[shotType] ?? 0) + 1;
      }
    }

    return distribution;
  }
}
