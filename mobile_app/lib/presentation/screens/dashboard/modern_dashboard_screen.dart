import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'dart:async';
import '../../providers/analysis_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/asset_constants.dart';

/// Modern Dashboard - Senior Flutter Developer Design
/// Features: Image Slider, Charts, Last 5 Attempts, Quick Links
class ModernDashboardScreen extends StatefulWidget {
  const ModernDashboardScreen({super.key});

  @override
  State<ModernDashboardScreen> createState() => _ModernDashboardScreenState();
}

class _ModernDashboardScreenState extends State<ModernDashboardScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentSlide = 0;
  Timer? _autoPlayTimer;
  String _timeRange = 'daily'; // daily, weekly, monthly

  @override
  void initState() {
    super.initState();
    _loadData();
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
      if (_pageController.hasClients) {
        final nextPage = (_currentSlide + 1) % 3; // 3 slides
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  Future<void> _loadData() async {
    final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
    // Optimized data fetching - only 20 analyses needed for dashboard
    await historyProvider.fetchHistory(limit: 20);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<HistoryProvider, AuthProvider, AnalysisProvider>(
      builder: (context, historyProvider, authProvider, analysisProvider, _) {
        final analyses = historyProvider.history;
        final user = authProvider.currentUser;
        final shotData = _getShotProgressData(analyses);

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            title: Image.asset(
              'assets/images/name.png',
              height: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Text('Dashboard', style: TextStyle(color: Colors.black87)),
            ),
            elevation: 1,
            backgroundColor: Colors.white, // header should be white
            iconTheme: const IconThemeData(color: Colors.black87),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  // Navigate to notifications
                },
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              await _loadData();
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              children: [
                // 1. IMAGE SLIDER - Welcome Cards Carousel
                _buildWelcomeCarousel(context, user?.firstName ?? 'Player'),
                const SizedBox(height: 24),

                // 2. SHOT PROGRESS CHART - Shot-Based Tracking
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildPerformanceChart(context, shotData),
                ),
                const SizedBox(height: 24),

                // 3. LAST 5 ATTEMPTS - Recent Analyses
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildLastFiveAttempts(context, analyses),
                ),
                const SizedBox(height: 24),

                // 4. QUICK LINKS - Navigation Grid
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildQuickLinks(context),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== IMAGE SLIDER ====================
  Widget _buildWelcomeCarousel(BuildContext context, String userName) {
    final slides = [
      _WelcomeSlide(
        title: 'Welcome Back, $userName!',
        subtitle: 'Ready to perfect your batting technique?',
        icon: Icons.sports_cricket,
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withAlpha((0.7 * 255).round()),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        imagePath: AssetConstants.heroBanner,
        isNetworkImage: false,
      ),
      _WelcomeSlide(
        title: 'Track Your Progress',
        subtitle: 'Every practice session counts towards mastery',
        icon: Icons.trending_up,
        gradient: const LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        imagePath: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=800&q=80',
        isNetworkImage: true,
      ),
      _WelcomeSlide(
        title: 'Improve Your Technique',
        subtitle: 'AI-powered insights for better performance',
        icon: Icons.emoji_events,
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6F00), Color(0xFFFFB74D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        imagePath: 'https://images.unsplash.com/photo-1624526267942-ab0ff8a3e972?w=800&q=80',
        isNetworkImage: true,
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentSlide = index;
              });
            },
            itemCount: slides.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5.0),
                child: _buildSlideCard(context, slides[index]),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Page Indicators
        AnimatedSmoothIndicator(
          activeIndex: _currentSlide,
          count: slides.length,
          effect: WormEffect(
            dotHeight: 8,
            dotWidth: 8,
            activeDotColor: Theme.of(context).primaryColor,
            dotColor: Colors.grey[300]!,
          ),
          onDotClicked: (index) {
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 800),
              curve: Curves.fastOutSlowIn,
            );
          },
        ),
      ],
    );
  }

  Widget _buildSlideCard(BuildContext context, _WelcomeSlide slide) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(horizontal: 5.0),
      decoration: BoxDecoration(
        gradient: slide.gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Image (local asset or network image)
          if (slide.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: slide.isNetworkImage
                  ? Image.network(
                      slide.imagePath!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      opacity: const AlwaysStoppedAnimation(0.3),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.black.withAlpha((0.1 * 255).round()),
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              color: Colors.white.withAlpha((0.5 * 255).round()),
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox.shrink();
                      },
                    )
                  : Image.asset(
                      slide.imagePath!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      opacity: const AlwaysStoppedAnimation(0.3),
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox.shrink();
                      },
                    ),
            ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((0.2 * 255).round()),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    slide.icon,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  slide.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  slide.subtitle,
                  style: TextStyle(
                      color: Colors.white.withAlpha((0.95 * 255).round()),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== PERFORMANCE CHART (Shot Progress Tracking) ====================
  Widget _buildPerformanceChart(BuildContext context, Map<String, Map<String, List<double>>> shotData) {
    // Check if we have any data
    final hasData = shotData.isNotEmpty &&
        shotData.values.any((dates) => dates.values.any((scores) => scores.isNotEmpty));

        if (kDebugMode) {
          debugPrint('📊 DEBUG: Building chart - hasData: $hasData, shotData.isEmpty: ${shotData.isEmpty}');
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.05 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title. Time range selector moved below the heading for a cleaner layout
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Shot Progress Tracking',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Time Range Selector below the heading - use Wrap so chips can wrap on small screens
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  const Text('View: ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  _buildTimeRangeChip('Daily', 'daily'),
                  _buildTimeRangeChip('Weekly', 'weekly'),
                  _buildTimeRangeChip('Monthly', 'monthly'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (!hasData)
            SizedBox(
              height: 200,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.show_chart, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 12),
                    Text(
                      'No progress data yet',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Complete a few analyses to see your improvement',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Legend (dynamic based on available shotData)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: (() {
                final shotColors = {
                  'Pull Shot': const Color(0xFF3b82f6),
                  'Drive': const Color(0xFF2d5a2d),
                  'Leg Glance': const Color(0xFF10b981),
                  'Sweep Shot': const Color(0xFFef4444),
                };

                final available = shotData.entries
                    .where((e) => e.value.values.any((scores) => scores.isNotEmpty))
                    .map((e) => e.key)
                    .toList();

                if (available.isEmpty) return <Widget>[];

                return available
                    .map((t) => _buildLegendItem(t, shotColors[t] ?? Colors.grey))
                    .toList();
              })(),
            ),
            const SizedBox(height: 16),

            // Chart - responsive height
            SizedBox(
              height: (() {
                final screenHeight = MediaQuery.of(context).size.height;
                final chosen = (screenHeight * 0.32).clamp(220.0, 360.0);
                return chosen;
              })(),
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 8),
                child: LineChart(_buildShotProgressLineChart(shotData)),
              ),
            ),
            const SizedBox(height: 20),

            // Shot Performance Summary
            _buildShotPerformanceSummary(shotData),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeRangeChip(String label, String value) {
    final isSelected = _timeRange == value;
    return InkWell(
      onTap: () {
        setState(() {
          _timeRange = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  LineChartData _buildShotProgressLineChart(Map<String, Map<String, List<double>>> shotData) {
    // Get all unique dates and sort them
    final allDates = <String>{};
    for (var dates in shotData.values) {
      allDates.addAll(dates.keys);
    }
    final sortedDates = allDates.toList()..sort();

    // Limit to last 3 data points for better mobile visibility
    final displayDates = sortedDates.length > 3
        ? sortedDates.sublist(sortedDates.length - 3)
        : sortedDates;

    if (kDebugMode) {
          debugPrint('📊 DEBUG: Chart has ${displayDates.length} dates to display');
    }

    // If no dates, return empty chart
    if (displayDates.isEmpty) {
          if (kDebugMode) debugPrint('📊 DEBUG: No dates to display');
      return LineChartData(
        lineBarsData: [],
        minX: 0,
        maxX: 1,
        minY: 0,
        maxY: 100,
      );
    }

    // Shot type colors (matching web)
    final shotColors = {
      'Pull Shot': const Color(0xFF3b82f6),   // Blue
      'Drive': const Color(0xFF2d5a2d),       // Cricket Green
      'Leg Glance': const Color(0xFF10b981), // Green
      'Sweep Shot': const Color(0xFFef4444), // Red
    };

    // Build line bars for each shot type
    final lineBars = <LineChartBarData>[];
    // Keep track of active shot types in the same order as lineBars
    final activeShotTypes = <String>[];

    shotData.forEach((shotType, dates) {
      final spots = <FlSpot>[];

      // For each display date, compute the average score for that date (if any)
      for (var i = 0; i < displayDates.length; i++) {
        final dateKey = displayDates[i];
        final scores = dates[dateKey] ?? <double>[];
        final avgScore = scores.isNotEmpty ? scores.reduce((a, b) => a + b) / scores.length : 0.0;
        spots.add(FlSpot(i.toDouble(), avgScore));
      }

      // Only add line if it has data (at least one non-zero point)
      if (spots.any((spot) => spot.y > 0)) {
        activeShotTypes.add(shotType);
        lineBars.add(
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            preventCurveOverShooting: true,
            color: shotColors[shotType] ?? Colors.grey,
            barWidth: 3.0,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4.5,
                  color: shotColors[shotType] ?? Colors.grey,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: (shotColors[shotType] ?? Colors.grey).withAlpha((0.08 * 255).round()),
              gradient: LinearGradient(
                colors: [
                  (shotColors[shotType] ?? Colors.grey).withAlpha((0.12 * 255).round()),
                  (shotColors[shotType] ?? Colors.grey).withAlpha((0.02 * 255).round()),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        );
      }
    });

    if (kDebugMode) debugPrint('📊 DEBUG: Built ${lineBars.length} line bars for chart');

    // If no lines have data, return empty chart data
    if (lineBars.isEmpty) {
      if (kDebugMode) debugPrint('📊 DEBUG: No line bars with data - chart will be empty');
    }

    return LineChartData(
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
  tooltipBgColor: Colors.white.withAlpha((0.95 * 255).round()),
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          tooltipMargin: 8,
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            return touchedSpots.map((LineBarSpot touchedSpot) {
              final shotType = (touchedSpot.barIndex >= 0 && touchedSpot.barIndex < activeShotTypes.length)
                  ? activeShotTypes[touchedSpot.barIndex]
                  : (shotData.keys.isNotEmpty ? shotData.keys.first : 'Shot');
              final score = touchedSpot.y.toStringAsFixed(1);
              return LineTooltipItem(
                '$shotType\n$score',
                TextStyle(
                  color: touchedSpot.bar.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
        getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
          return spotIndexes.map((index) {
                return TouchedSpotIndicatorData(
              FlLine(
                color: barData.color?.withAlpha((0.5 * 255).round()) ?? Colors.grey,
                strokeWidth: 2,
                dashArray: [5, 5],
              ),
              FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: barData.color ?? Colors.grey,
                    strokeWidth: 3,
                    strokeColor: Colors.white,
                  );
                },
              ),
            );
          }).toList();
        },
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 20,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.withAlpha((0.15 * 255).round()),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= displayDates.length || index < 0) return const SizedBox.shrink();

              // Smart label interval: show fewer labels on mobile
              // Show first, last, and every 2nd or 3rd label
              final showEvery = displayDates.length > 7 ? 2 : 1;
              if (index != 0 && index != displayDates.length - 1 && index % showEvery != 0) {
                return const SizedBox.shrink();
              }

              final date = displayDates[index];

              // Handle different date formats based on time range
              String label;
              try {
                if (_timeRange == 'monthly') {
                  // Format: "2025-01"
                  final parts = date.split('-');
                  label = '${parts[1]}/${parts[0].substring(2)}'; // "01/25"
                } else {
                  // Format: "2025-01-15"
                  final parsedDate = DateTime.parse(date);
                  label = '${parsedDate.month}/${parsedDate.day}';
                }
              } catch (e) {
                label = '';
              }

              return Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
            interval: 1,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 20,
            reservedSize: 38,
            getTitlesWidget: (value, meta) {
              return Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.right,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          left: BorderSide(color: Colors.grey.withAlpha((0.2 * 255).round())),
          bottom: BorderSide(color: Colors.grey.withAlpha((0.2 * 255).round())),
        ),
      ),
      minX: 0,
      maxX: (displayDates.length - 1).toDouble(),
      minY: 0,
      maxY: 100,
      lineBarsData: lineBars,
    );
  }

  Widget _buildShotPerformanceSummary(Map<String, Map<String, List<double>>> shotData) {
    final shotTypes = ['Pull Shot', 'Drive', 'Leg Glance', 'Sweep Shot'];
    final shotColors = {
      'Pull Shot': const Color(0xFF3b82f6),
      'Drive': const Color(0xFF2d5a2d),
      'Leg Glance': const Color(0xFF10b981),
      'Sweep Shot': const Color(0xFFef4444),
    };

    // Responsive grid: prefer 2 columns on small screens, 4 on larger
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxis = screenWidth > 700 ? 4 : 2;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxis,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      // Use a taller aspect ratio for fewer columns
      childAspectRatio: crossAxis == 4 ? 0.75 : 1.1,
      children: shotTypes.map((shotType) {
        final dates = shotData[shotType] ?? {};
        final allScores = <double>[];
        for (var scores in dates.values) {
          allScores.addAll(scores);
        }

        final avgScore = allScores.isNotEmpty
            ? (allScores.reduce((a, b) => a + b) / allScores.length).round()
            : 0;
        final bestScore = allScores.isNotEmpty ? allScores.reduce((a, b) => a > b ? a : b).round() : 0;
        final sessionCount = dates.values.where((scores) => scores.isNotEmpty).length;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Color dot
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: shotColors[shotType],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 8),
              // Shot name
              Text(
                shotType,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              // Avg & Best scores (same line like web)
              Text(
                'Avg: $avgScore | Best: $bestScore',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Session count
              Text(
                '$sessionCount ${_timeRange == "daily" ? "sessions" : _timeRange == "weekly" ? "weeks" : "months"}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  // ==================== LAST 5 ATTEMPTS ====================
  Widget _buildLastFiveAttempts(BuildContext context, List analyses) {
    final lastFive = analyses.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.05 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Last 5 Attempts',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  // Navigate to full history
                  Navigator.of(context).pushNamed('/history');
                },
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('View All'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (lastFive.isEmpty)
            SizedBox(
              height: 150,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 48, color: Colors.grey[300]),
                    const SizedBox(height: 12),
                    Text(
                      'No attempts yet',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Start analyzing your batting technique',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...lastFive.asMap().entries.map((entry) {
              final index = entry.key;
              final analysis = entry.value;
              final isLast = index == lastFive.length - 1;

              return _buildAttemptCard(
                context,
                analysis,
                index + 1,
                isLast,
              );
            }),
        ],
      ),
    );
  }

  Widget _buildAttemptCard(
    BuildContext context,
    dynamic analysis,
    int attemptNumber,
    bool isLast,
  ) {
    final score = analysis.overallScore ?? 0.0;
    final shotType = analysis.shotClassification?.predictedShot ?? 'Unknown';
    final date = analysis.createdAt;
    final scoreColor = _getScoreColor(score);

    return Column(
      children: [
        InkWell(
          onTap: () {
            // Navigate to analysis details
            Navigator.of(context).pushNamed(
              '/analysis-detail',
              arguments: analysis.id,
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                // Attempt Number Badge
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        scoreColor.withAlpha((0.8 * 255).round()),
                        scoreColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '#$attemptNumber',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Attempt Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shotType,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(date),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Score Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                    color: scoreColor.withAlpha((0.15 * 255).round()),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: scoreColor.withAlpha((0.3 * 255).round()),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _getScoreIcon(score),
                        color: scoreColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        score.toStringAsFixed(1),
                        style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isLast) const SizedBox(height: 12),
      ],
    );
  }

  // ==================== QUICK LINKS ====================
  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 16.0),
          child: Text(
            'Quick Links',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.0,
          children: [
            _buildQuickLinkCard(
              context,
              icon: Icons.show_chart,
              label: 'Progress',
              color: Colors.blue,
              onTap: () => Navigator.of(context).pushNamed('/progress'),
            ),
            _buildQuickLinkCard(
              context,
              icon: Icons.school,
              label: 'Technique',
              color: Colors.green,
              onTap: () => Navigator.of(context).pushNamed('/technique-guide'),
            ),
            _buildQuickLinkCard(
              context,
              icon: Icons.history,
              label: 'History',
              color: Colors.orange,
              onTap: () => Navigator.of(context).pushNamed('/history'),
            ),
            _buildQuickLinkCard(
              context,
              icon: Icons.person,
              label: 'Profile',
              color: Colors.purple,
              onTap: () => Navigator.of(context).pushNamed('/profile'),
            ),
            _buildQuickLinkCard(
              context,
              icon: Icons.add_a_photo,
              label: 'Analyze',
              color: Colors.teal,
              onTap: () {
                // Navigate to upload screen
              },
            ),
            _buildQuickLinkCard(
              context,
              icon: Icons.settings,
              label: 'Settings',
              color: Colors.blueGrey,
              onTap: () {
                // Navigate to settings
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickLinkCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((0.03 * 255).round()),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withAlpha((0.15 * 255).round()),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== DATA HELPERS ====================
  Map<String, Map<String, List<double>>> _getShotProgressData(List analyses) {
    if (analyses.isEmpty) {
      if (kDebugMode) debugPrint('📊 DEBUG: No analyses data');
      return {};
    }

    if (kDebugMode) debugPrint('📊 DEBUG: Processing ${analyses.length} analyses');

    // Initialize shot data structure
    final shotData = <String, Map<String, List<double>>>{
      'Pull Shot': {},
      'Drive': {},
      'Leg Glance': {},
      'Sweep Shot': {},
    };

    int processedCount = 0;

    // Process each analysis
    for (final analysis in analyses) {
      if (analysis.overallScore == null || analysis.overallScore == 0) {
        if (kDebugMode) debugPrint('📊 DEBUG: Skipping analysis - no score');
        continue;
      }

      // Get shot type (handle different field names)
      final shotType = analysis.shotClassification?.predictedShot ??
          analysis.shotType ??
          'Drive'; // Default to Drive if not specified

      // Skip Unknown shots
      if (shotType.toLowerCase() == 'unknown') {
        if (kDebugMode) debugPrint('📊 DEBUG: Skipping analysis - Unknown shot type');
        continue;
      }

  if (kDebugMode) debugPrint('📊 DEBUG: Analysis ${processedCount + 1} - Shot: $shotType, Score: ${analysis.overallScore}');

      final score = analysis.overallScore!.toDouble();
      final date = analysis.createdAt;
      processedCount++;

      // Format date key based on time range
      String dateKey;
      switch (_timeRange) {
        case 'weekly':
          // Get week start date (Sunday) - use subtract to handle month boundaries correctly
          final weekStart = date.subtract(Duration(days: date.weekday % 7));
          dateKey = weekStart.toIso8601String().split('T')[0];
          break;
        case 'monthly':
          dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
          break;
        default: // daily
          dateKey = date.toIso8601String().split('T')[0];
          break;
      }

      // Initialize shot type if not exists (for dynamic shot types)
      if (!shotData.containsKey(shotType)) {
        shotData[shotType] = {};
      }

      // Add score to the appropriate date
      if (!shotData[shotType]!.containsKey(dateKey)) {
        shotData[shotType]![dateKey] = [];
      }
      shotData[shotType]![dateKey]!.add(score);
    }

  if (kDebugMode) debugPrint('📊 DEBUG: Processed $processedCount analyses');
  if (kDebugMode) debugPrint('📊 DEBUG: Shot data structure:');
    shotData.forEach((shot, dates) {
      final totalDates = dates.length;
      final totalScores = dates.values.fold<int>(0, (sum, scores) => sum + scores.length);
  if (kDebugMode) debugPrint('   $shot: $totalDates dates, $totalScores scores');
    });

    return shotData;
  }

  // ==================== UI HELPERS ====================
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.month}/${date.day}/${date.year}';
  }

  Color _getScoreColor(double score) {
    if (score >= 90) return Colors.green;
    if (score >= 75) return Colors.blue;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  IconData _getScoreIcon(double score) {
    if (score >= 90) return Icons.star;
    if (score >= 75) return Icons.trending_up;
    if (score >= 60) return Icons.remove_circle_outline;
    return Icons.trending_down;
  }
}

// ==================== SLIDE MODEL ====================
class _WelcomeSlide {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final String? imagePath;
  final bool isNetworkImage;

  _WelcomeSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    this.imagePath,
    this.isNetworkImage = false,
  });
}
