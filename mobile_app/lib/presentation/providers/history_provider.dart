import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../data/datasources/remote/api_client.dart';
import '../../data/datasources/local/secure_storage.dart';
import '../../data/models/analysis_model.dart';
import '../../core/constants/api_constants.dart';

/// History Provider
/// Manages analysis history and statistics
class HistoryProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  // State
  List<AnalysisModel> _history = [];
  Map<String, dynamic>? _statistics;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _filterStatus;
  String? _sortBy = 'created_at';
  int _currentPage = 1;
  bool _hasMoreData = true;

  // Getters
  List<AnalysisModel> get history => _history;
  Map<String, dynamic>? get statistics => _statistics;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  String? get filterStatus => _filterStatus;
  String? get sortBy => _sortBy;
  bool get hasMoreData => _hasMoreData;

  /// Fetch analysis history
  Future<void> fetchHistory({
    int page = 1,
    int limit = 20,
    String? status,
    String? sortBy,
    bool loadMore = false,
  }) async {
    if (loadMore) {
      _isLoadingMore = true;
    } else {
      _isLoading = true;
      _currentPage = 1;
    }

    _clearError();
    notifyListeners();

    try {
      // Get userId from token
      final userId = await _getUserIdFromToken();
      if (userId == null) {
        throw Exception('User ID not found');
      }

      final response = await _apiClient.get(
        ApiConstants.analysesList(userId),
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
          if (sortBy != null) 'sort_by': sortBy,
        },
      );

      final analysesList = (response.data['analyses'] as List)
          .map((json) => AnalysisModel.fromJson(json))
          .toList();

      if (page == 1) {
        _history = analysesList;
      } else {
        _history.addAll(analysesList);
      }

      _currentPage = page;
      _hasMoreData = analysesList.length >= limit;

      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _setError('Failed to fetch history');
      _isLoading = false;
      _isLoadingMore = false;
      debugPrint('Fetch history error: $e');
      notifyListeners();
    }
  }

  /// Load more analyses (pagination)
  Future<void> loadMore() async {
    if (!_isLoadingMore && _hasMoreData) {
      await fetchHistory(
        page: _currentPage + 1,
        status: _filterStatus,
        sortBy: _sortBy,
        loadMore: true,
      );
    }
  }

  /// Refresh history
  Future<void> refreshHistory() async {
    await fetchHistory(
      page: 1,
      status: _filterStatus,
      sortBy: _sortBy,
    );
  }

  /// Set status filter
  Future<void> setStatusFilter(String? status) async {
    _filterStatus = status;
    await fetchHistory(page: 1, status: status, sortBy: _sortBy);
  }

  /// Set sort order
  Future<void> setSortBy(String? sortBy) async {
    _sortBy = sortBy;
    await fetchHistory(page: 1, status: _filterStatus, sortBy: sortBy);
  }

  /// Clear filters
  Future<void> clearFilters() async {
    _filterStatus = null;
    _sortBy = 'created_at';
    await fetchHistory(page: 1);
  }

  /// Fetch user statistics
  Future<void> fetchStatistics() async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.get(ApiConstants.statistics);

      _statistics = response.data['statistics'];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _setError('Failed to fetch statistics');
      _isLoading = false;
      debugPrint('Fetch statistics error: $e');
      notifyListeners();
    }
  }

  /// Get favorite analyses
  List<AnalysisModel> get favoriteAnalyses {
    return _history.where((analysis) => analysis.isFavorite).toList();
  }

  /// Get completed analyses
  List<AnalysisModel> get completedAnalyses {
    return _history.where((analysis) => analysis.isCompleted).toList();
  }

  /// Get processing analyses
  List<AnalysisModel> get processingAnalyses {
    return _history.where((analysis) => analysis.isProcessing).toList();
  }

  /// Get failed analyses
  List<AnalysisModel> get failedAnalyses {
    return _history.where((analysis) => analysis.isFailed).toList();
  }

  /// Get analyses by date range
  List<AnalysisModel> getAnalysesByDateRange(DateTime start, DateTime end) {
    return _history.where((analysis) {
      return analysis.createdAt.isAfter(start) && analysis.createdAt.isBefore(end);
    }).toList();
  }

  /// Get analyses by shot type
  List<AnalysisModel> getAnalysesByShotType(String shotType) {
    return _history.where((analysis) {
      return analysis.shotClassification?.predictedShot == shotType;
    }).toList();
  }

  /// Get average score
  double get averageScore {
    final completed = completedAnalyses;
    if (completed.isEmpty) return 0.0;

    final totalScore = completed.fold<double>(
      0.0,
      (sum, analysis) => sum + (analysis.overallScore ?? 0.0),
    );

    return totalScore / completed.length;
  }

  /// Get total analyses count
  int get totalAnalyses => _history.length;

  /// Get completed count
  int get completedCount => completedAnalyses.length;

  /// Get favorite count
  int get favoriteCount => favoriteAnalyses.length;

  // Helper to get user ID from JWT token
  Future<String?> _getUserIdFromToken() async {
    try {
      final storage = SecureStorageService();
      final token = await storage.getAccessToken();
      if (token == null) return null;

      // Decode JWT token to get user_id
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(resp);

      return payloadMap['user_id'] ?? payloadMap['sub'];
    } catch (e) {
      debugPrint('Error getting user ID from token: $e');
      return null;
    }
  }

  /// Get most common shot type
  String? get mostCommonShotType {
    if (_history.isEmpty) return null;

    final shotCounts = <String, int>{};
    for (final analysis in completedAnalyses) {
      final shot = analysis.shotClassification?.predictedShot;
      if (shot != null) {
        shotCounts[shot] = (shotCounts[shot] ?? 0) + 1;
      }
    }

    if (shotCounts.isEmpty) return null;

    return shotCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // Private helper methods
  void _setError(String? error) {
    _errorMessage = error;
  }

  void _clearError() {
    _errorMessage = null;
  }

}
