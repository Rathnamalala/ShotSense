import '../datasources/remote/api_client.dart';
import '../../core/constants/api_constants.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  final ApiClient _apiClient = ApiClient();

  /// Get comprehensive user dashboard with all analytics
  Future<Map<String, dynamic>> getUserDashboard(String userId) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.userDashboard(userId),
      );

      if (response.data['success'] == true) {
        return response.data['dashboard'] ?? {};
      }

      return {};
    } catch (e) {
      debugPrint('❌ Get user dashboard error: $e');
      rethrow;
    }
  }

  /// Get overall statistics (uses dashboard endpoint)
  Future<Map<String, dynamic>> getStatistics({String? userId}) async {
    try {
      // Use provided userId or fall back to 'current' for testing
      final userIdToUse = userId ?? 'current';

      final dashboard = await getUserDashboard(userIdToUse);

      // Extract and transform data for dashboard compatibility
      return {
        'totalAnalyses': dashboard['quick_stats']?['total_analyses'] ?? 0,
        'averageScore':
            dashboard['current_performance']?['overall_rating'] ?? 0.0,
        'bestScore': dashboard['quick_stats']?['best_score'] ?? 0,
        'weeklyCount': dashboard['quick_stats']?['this_week'] ?? 0,
        'improvementPercentage': _calculateImprovement(dashboard),
        'shotTypeBreakdown': _extractShotBreakdown(dashboard),
        'peerComparison': _extractPeerComparison(dashboard),
        'aiInsights': _extractAIInsights(dashboard),
      };
    } catch (e) {
      debugPrint('❌ Get statistics error: $e');
      // Return empty data instead of throwing to prevent dashboard crash
      return {
        'totalAnalyses': 0,
        'averageScore': 0.0,
        'bestScore': 0,
        'weeklyCount': 0,
        'improvementPercentage': 0.0,
        'shotTypeBreakdown': {},
      };
    }
  }

  /// Get shot type breakdown
  Future<Map<String, dynamic>> getShotTypeBreakdown() async {
    try {
      final stats = await getStatistics();
      final breakdown = stats['shotTypeBreakdown'];
      if (breakdown is Map) {
        return Map<String, dynamic>.from(breakdown);
      }
      return {};
    } catch (e) {
      debugPrint('❌ Get shot type breakdown error: $e');
      return {};
    }
  }

  /// Get shot-wise analytics
  Future<Map<String, dynamic>> getShotAnalytics(String userId,
      {String period = 'all'}) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.shotAnalytics(userId),
        queryParameters: {'period': period},
      );

      if (response.data['success'] == true) {
        return response.data['shot_analytics'] ?? {};
      }

      return {};
    } catch (e) {
      debugPrint('❌ Get shot analytics error: $e');
      rethrow;
    }
  }

  /// Get time-based analytics
  Future<Map<String, dynamic>> getTimeAnalytics(String userId,
      {String granularity = 'monthly'}) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.timeAnalytics(userId),
        queryParameters: {'granularity': granularity},
      );

      if (response.data['success'] == true) {
        return response.data['time_analytics'] ?? {};
      }

      return {};
    } catch (e) {
      debugPrint('❌ Get time analytics error: $e');
      rethrow;
    }
  }

  /// Get shot comparison with peers
  Future<Map<String, dynamic>> getShotComparison(String userId) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.shotComparison(userId),
      );

      if (response.data['success'] == true) {
        return response.data['comparison'] ?? {};
      }

      return {};
    } catch (e) {
      debugPrint('❌ Get shot comparison error: $e');
      rethrow;
    }
  }

  /// Get performance trends
  Future<Map<String, dynamic>> getPerformanceTrends(
    String userId, {
    String granularity = 'monthly',
    List<String>? shots,
  }) async {
    try {
      final queryParams = {
        'granularity': granularity,
        if (shots != null) 'shots': shots,
      };

      final response = await _apiClient.get(
        ApiConstants.performanceTrends(userId),
        queryParameters: queryParams,
      );

      if (response.data['success'] == true) {
        return response.data['trends'] ?? {};
      }

      return {};
    } catch (e) {
      debugPrint('❌ Get performance trends error: $e');
      rethrow;
    }
  }

  /// Get leaderboard
  Future<List<Map<String, dynamic>>> getLeaderboard({
    String category = 'overall',
    String? shot,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'category': category,
        if (shot != null) 'shot': shot,
        'limit': limit,
      };

      final response = await _apiClient.get(
        ApiConstants.leaderboard,
        queryParameters: queryParams,
      );

      if (response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(
            response.data['leaderboard'] ?? []);
      }

      return [];
    } catch (e) {
      debugPrint('❌ Get leaderboard error: $e');
      return [];
    }
  }

  // Helper methods to extract data from dashboard

  double _calculateImprovement(Map<String, dynamic> dashboard) {
    try {
      final performanceTrends = dashboard['performance_trends'];
      if (performanceTrends != null && performanceTrends is Map) {
        final improvement = performanceTrends['overall_improvement_rate'];
        if (improvement != null) {
          return improvement.toDouble();
        }
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Map<String, dynamic> _extractShotBreakdown(Map<String, dynamic> dashboard) {
    try {
      final shotDistribution = dashboard['shot_distribution'];
      if (shotDistribution != null && shotDistribution is Map) {
        // Convert to percentage-based distribution for pie chart
        Map<String, dynamic> breakdown = {};
        int total = 0;

        shotDistribution.forEach((key, value) {
          if (value is Map && value['count'] != null) {
            total += (value['count'] as num).toInt();
          }
        });

        if (total > 0) {
          shotDistribution.forEach((key, value) {
            if (value is Map && value['count'] != null) {
              int count = (value['count'] as num).toInt();
              breakdown[key] = ((count / total) * 100).round();
            }
          });
        }

        return breakdown;
      }
      return {};
    } catch (e) {
      debugPrint('Error extracting shot breakdown: $e');
      return {};
    }
  }

  Map<String, dynamic>? _extractPeerComparison(Map<String, dynamic> dashboard) {
    try {
      final comparison = dashboard['peer_comparison'];
      if (comparison != null && comparison is Map) {
        return {
          'yourScore': comparison['your_rating'] ?? 0.0,
          'averageScore': comparison['peer_average_rating'] ?? 0.0,
          'percentile': comparison['percentile_rank'] ?? 0,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic>? _extractAIInsights(Map<String, dynamic> dashboard) {
    try {
      final insights = dashboard['ai_insights'];
      if (insights != null && insights is Map) {
        return {
          'message': insights['summary'] ??
              insights['recommendation'] ??
              'Keep practicing to improve your technique!',
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get progress analytics (legacy method)
  Future<Map<String, dynamic>> getProgressAnalytics({
    DateTime? startDate,
    DateTime? endDate,
    String? shotType,
  }) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.analyticsProgress,
        queryParameters: {
          if (startDate != null) 'startDate': startDate.toIso8601String(),
          if (endDate != null) 'endDate': endDate.toIso8601String(),
          if (shotType != null) 'shotType': shotType,
        },
      );
      return response.data;
    } catch (e) {
      debugPrint('❌ Get progress analytics error: $e');
      rethrow;
    }
  }

  /// Get trend analytics (legacy method)
  Future<Map<String, dynamic>> getTrendAnalytics({
    String period = 'week', // week, month, year
    String? metric,
  }) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.analyticsTrends,
        queryParameters: {
          'period': period,
          if (metric != null) 'metric': metric,
        },
      );
      return response.data;
    } catch (e) {
      debugPrint('❌ Get trend analytics error: $e');
      rethrow;
    }
  }

  /// Calculate improvement percentage
  double calculateImprovement({
    required double currentScore,
    required double previousScore,
  }) {
    if (previousScore == 0) return 0;
    return ((currentScore - previousScore) / previousScore) * 100;
  }
}
