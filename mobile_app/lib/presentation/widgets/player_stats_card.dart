import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_constants.dart';

/// Player Statistics Card with Web-Style Layout
class PlayerStatsCard extends StatelessWidget {
  final PlayerStatsModel playerStats;

  const PlayerStatsCard({
    super.key,
    required this.playerStats,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Performance Metrics',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Chip(
                  label: Text(
                    playerStats.playingLevel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: _getLevelColor(playerStats.playingLevel),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Overall Rating Circle
            Center(
              child: _buildOverallRating(context),
            ),
            const SizedBox(height: 24),

            // Performance Bars
            _buildMetricBar(
              context,
              'Accuracy',
              playerStats.avgAccuracyScore,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildMetricBar(
              context,
              'Timing',
              playerStats.avgTimingScore,
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildMetricBar(
              context,
              'Power',
              playerStats.avgPowerScore,
              Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildMetricBar(
              context,
              'Balance',
              playerStats.avgBalanceScore,
              Colors.purple,
            ),
            const SizedBox(height: 12),
            _buildMetricBar(
              context,
              'Technique',
              playerStats.avgTechniqueScore,
              Colors.red,
            ),
            const SizedBox(height: 20),

            // Stats Summary
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  'Total\nAnalyses',
                  '${playerStats.totalAnalyses}',
                  Icons.analytics,
                ),
                _buildStatItem(
                  context,
                  'Improvement\nRate',
                  '${playerStats.improvementRate.toStringAsFixed(1)}%',
                  Icons.trending_up,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallRating(BuildContext context) {
    final rating = playerStats.overallRating;
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getRatingColor(rating),
            _getRatingColor(rating).withAlpha((0.7 * 255).round()),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: _getRatingColor(rating).withAlpha((0.3 * 255).round()),
            blurRadius: 15,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Text(
            'Overall',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBar(
    BuildContext context,
    String label,
    double value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey.withAlpha((0.2 * 255).round()),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            FractionallySizedBox(
              widthFactor: value / 100,
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color,
                      color.withAlpha((0.7 * 255).round()),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: color.withAlpha((0.3 * 255).round()),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: Theme.of(context).primaryColor,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
      ],
    );
  }

  Color _getRatingColor(double rating) {
    if (rating >= 85) return Colors.green;
    if (rating >= 70) return Colors.lightGreen;
    if (rating >= 60) return Colors.orange;
    return Colors.red;
  }

  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'professional':
        return Colors.purple;
      case 'advanced':
        return Colors.blue;
      case 'intermediate':
        return Colors.green;
      case 'beginner':
      default:
        return Colors.orange;
    }
  }
}

/// Skill Progress Line Chart Widget
class SkillProgressChart extends StatelessWidget {
  final PlayerStatsModel? playerStats;
  final List<dynamic>? analyses; // Real analysis data from database

  const SkillProgressChart({
    super.key,
    this.playerStats,
    this.analyses,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint(
        '🎯 SkillProgressChart: Building with ${analyses?.length ?? 0} analyses');

    // Use real analysis data if available, otherwise show message
    if (analyses == null || analyses!.isEmpty) {
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 24.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.withAlpha((0.1 * 255).round()),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timeline,
                    size: 48,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'No Analysis Data Yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload your first shot to start tracking\nyour batting progress!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to analysis upload
                  },
                  icon: const Icon(Icons.add_a_photo, size: 20),
                  label: const Text('Upload Shot'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    debugPrint('🎯 Processing ${analyses!.length} analyses for chart...');

    // Group analyses by shot type (like web dashboard)
    final Map<String, List<FlSpot>> shotTypeData = _groupByShotType(analyses!);

    debugPrint('🎯 Shot type data groups: ${shotTypeData.length}');

    // If no valid data after grouping, show message
    if (shotTypeData.isEmpty) {
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 24.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha((0.1 * 255).round()),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.pending_actions,
                    size: 40,
                    color: Colors.orange[700],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Processing Your Data',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your analyses are being processed.\nCheck back soon for your progress chart!',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${analyses!.length} ${analyses!.length == 1 ? 'analysis' : 'analyses'} found',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shot Progress',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last 7 Days Performance',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .primaryColor
                        .withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.show_chart,
                        size: 16,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${shotTypeData.length} ${shotTypeData.length == 1 ? 'Shot' : 'Shots'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Chart Container with proper sizing
            Container(
              height: 240,
              padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              child: ClipRect(
                child: LineChart(
                  LineChartData(
                    clipData: const FlClipData.all(),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 20,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey.withAlpha((0.2 * 255).round()),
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
                          reservedSize: 35,
                          interval: 1,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            // Show date labels from analyses
                            final maxIndex = _getMaxX(shotTypeData).toInt();
                            if (value.toInt() >= 0 &&
                                value.toInt() <= maxIndex &&
                                analyses!.length > value.toInt()) {
                              final index =
                                  analyses!.length - 1 - value.toInt();
                              if (index >= 0 && index < analyses!.length) {
                                final date = analyses![index].createdAt;
                                if (date != null) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      '${date.month}/${date.day}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                      ),
                                    ),
                                  );
                                }
                              }
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 20,
                          reservedSize: 45,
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
                            color: Colors.grey.withAlpha((0.3 * 255).round()),
                            width: 1),
                        left: BorderSide(
                            color: Colors.grey.withAlpha((0.3 * 255).round()),
                            width: 1),
                      ),
                    ),
                    minX: 0,
                    maxX: _getMaxX(shotTypeData),
                    minY: 0,
                    maxY: 100,
                    lineBarsData: _buildLinesForShotTypes(shotTypeData),
                    lineTouchData: LineTouchData(
                      enabled: true,
                      touchTooltipData: LineTouchTooltipData(
                        tooltipBgColor:
                            Colors.blueGrey.withAlpha((0.8 * 255).round()),
                        getTooltipItems: (List<LineBarSpot> touchedSpots) {
                          return touchedSpots.map((spot) {
                            return LineTooltipItem(
                              '${spot.y.toStringAsFixed(1)}%',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Shot Types Legend
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.analytics, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        'Shot Types',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.start,
                    spacing: 12,
                    runSpacing: 10,
                    children: _buildShotLegends(shotTypeData),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartBarData _buildLineChartBarData(
      List<FlSpot> spots, Color color, String label) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          return FlDotCirclePainter(
            radius: 4,
            color: Colors.white,
            strokeWidth: 2,
            strokeColor: color,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        color: color.withAlpha((0.1 * 255).round()),
      ),
    );
  }

  // Group analyses by shot type (like web dashboard)
  Map<String, List<FlSpot>> _groupByShotType(List<dynamic> analyses) {
    final Map<String, List<FlSpot>> shotTypeData = {};

    // Filter analyses from the last 7 days
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    final recentAnalyses = analyses
        .where((analysis) {
          try {
            final createdAt = analysis.createdAt;
            return createdAt != null && createdAt.isAfter(sevenDaysAgo);
          } catch (e) {
            return false;
          }
        })
        .toList()
        .reversed
        .toList();

    debugPrint(
        '📊 Filtered ${recentAnalyses.length} analyses from last 7 days...');
    debugPrint(
        '📊 Date range: ${sevenDaysAgo.toString()} to ${now.toString()}');

    // Debug: Show dates of filtered analyses
    if (recentAnalyses.isNotEmpty) {
      debugPrint('📊 First analysis date: ${recentAnalyses.first.createdAt}');
      debugPrint('📊 Last analysis date: ${recentAnalyses.last.createdAt}');
    }

    for (int i = 0; i < recentAnalyses.length; i++) {
      final analysis = recentAnalyses[i];

      // Get shot type from analysis - use predictedShot field
      String shotType = 'Drive'; // Default
      try {
        if (analysis.shotClassification != null &&
            analysis.shotClassification.predictedShot != null) {
          shotType = analysis.shotClassification.predictedShot;
          debugPrint('Analysis $i: Found shot type = $shotType');
        } else {
          debugPrint(
              'Analysis $i: No shot classification, using default Drive');
        }
      } catch (e) {
        debugPrint('Analysis $i: Error getting shot type: $e');
        shotType = 'Drive';
      }

      // Get overall score
      double score = 0.0;
      try {
        if (analysis.overallScore != null) {
          score = analysis.overallScore.toDouble();
          debugPrint('Analysis $i: Score = $score');
        } else {
          debugPrint('Analysis $i: No overall score');
        }
      } catch (e) {
        debugPrint('Analysis $i: Error getting score: $e');
        score = 0.0;
      }

      // Only add if we have a valid score
      if (score > 0) {
        // Initialize shot type if not exists
        if (!shotTypeData.containsKey(shotType)) {
          shotTypeData[shotType] = [];
          debugPrint('Created new entry for shot type: $shotType');
        }

        // Add data point
        shotTypeData[shotType]!.add(FlSpot(i.toDouble(), score));
      }
    }

    debugPrint('📊 Final shot type data:');
    shotTypeData.forEach((type, spots) {
      debugPrint('  $type: ${spots.length} points');
    });

    // If we only have one shot type and it's all Drive, expand to show more variety
    if (shotTypeData.length == 1 && shotTypeData.containsKey('Drive')) {
      debugPrint(
          '⚠️ Only Drive shots found in last 7 days. Expanding to show more shot variety...');

      // Take more analyses to get shot variety (up to 50 or all available)
      final expandedAnalyses = analyses.take(50).toList().reversed.toList();
      debugPrint(
          '📊 Expanding to ${expandedAnalyses.length} total analyses for variety...');

      // Re-process with expanded set
      shotTypeData.clear();
      for (int i = 0; i < expandedAnalyses.length; i++) {
        final analysis = expandedAnalyses[i];

        String shotType = 'Drive';
        try {
          if (analysis.shotClassification != null &&
              analysis.shotClassification.predictedShot != null) {
            shotType = analysis.shotClassification.predictedShot;
          }
        } catch (e) {
          shotType = 'Drive';
        }

        double score = 0.0;
        try {
          if (analysis.overallScore != null) {
            score = analysis.overallScore.toDouble();
          }
        } catch (e) {
          score = 0.0;
        }

        if (score > 0) {
          if (!shotTypeData.containsKey(shotType)) {
            shotTypeData[shotType] = [];
            debugPrint('📊 Added shot type: $shotType');
          }
          shotTypeData[shotType]!.add(FlSpot(i.toDouble(), score));
        }
      }

      debugPrint('📊 After expansion - shot types found:');
      shotTypeData.forEach((type, spots) {
        debugPrint('  $type: ${spots.length} points');
      });
    }

    return shotTypeData;
  }

  // Build line chart bars for each shot type
  List<LineChartBarData> _buildLinesForShotTypes(
      Map<String, List<FlSpot>> shotTypeData) {
    final List<LineChartBarData> lines = [];

    shotTypeData.forEach((shotType, spots) {
      if (spots.isNotEmpty) {
        final colorValue = AppConstants.shotTypeColors[shotType] ?? 0xFF9E9E9E;
        final color = Color(colorValue);
        lines.add(_buildLineChartBarData(spots, color, shotType));
      }
    });

    return lines;
  }

  // Get max X value for chart
  double _getMaxX(Map<String, List<FlSpot>> shotTypeData) {
    double max = 0;
    shotTypeData.forEach((_, spots) {
      if (spots.isNotEmpty) {
        final spotMax = spots.map((s) => s.x).reduce((a, b) => a > b ? a : b);
        if (spotMax > max) max = spotMax;
      }
    });
    return max.clamp(1, 14);
  }

  // Build legend items for each shot type
  List<Widget> _buildShotLegends(Map<String, List<FlSpot>> shotTypeData) {
    return shotTypeData.keys.map((shotType) {
      final colorValue = AppConstants.shotTypeColors[shotType] ?? 0xFF9E9E9E;
      final color = Color(colorValue);
      return _buildLegendItem(shotType, color);
    }).toList();
  }

  Widget _buildLegendItem(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha((0.3 * 255).round())),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}
