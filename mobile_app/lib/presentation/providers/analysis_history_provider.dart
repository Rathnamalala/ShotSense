import 'package:flutter/foundation.dart';
import '../../data/models/analysis_model.dart';
import '../../data/repositories/analysis_repository.dart';

/// Analysis History Provider (Production-Ready)
/// Manages analysis history state for History and Progress screens
/// Uses repository pattern for clean architecture
class AnalysisHistoryProvider with ChangeNotifier {
  final AnalysisRepository _repository = AnalysisRepository();

  // State
  List<AnalysisModel> _analyses = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<AnalysisModel> get analyses => _analyses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  // Computed getters
  List<AnalysisModel> get completedAnalyses =>
      _analyses.where((a) => a.isCompleted).toList();

  List<AnalysisModel> get failedAnalyses =>
      _analyses.where((a) => a.isFailed).toList();

  List<AnalysisModel> get processingAnalyses =>
      _analyses.where((a) => a.isProcessing).toList();

  int get totalCount => _analyses.length;

  int get completedCount => completedAnalyses.length;

  double get averageScore {
    final completed = completedAnalyses.where((a) => a.overallScore != null);
    if (completed.isEmpty) return 0;

    final total = completed.fold<double>(
      0,
      (sum, a) => sum + (a.overallScore ?? 0),
    );
    return total / completed.length;
  }

  /// Fetch all analyses
  /// Use this for History and Progress screens
  /// @param userId - Optional user ID, if not provided will try to get from token
  Future<void> fetchAnalyses({
    bool forceRefresh = false,
    String? userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      debugPrint('📥 AnalysisHistoryProvider: Fetching analyses...');
      debugPrint('📥 User ID: $userId');
      debugPrint('📥 Limit: 100, ForceRefresh: $forceRefresh');

      _analyses = await _repository.getAllAnalyses(
        forceRefresh: forceRefresh,
        limit: 100, // Backend max is 100 analyses
        userId: userId,
      );

      debugPrint('✅ AnalysisHistoryProvider: Got ${_analyses.length} analyses');
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ AnalysisHistoryProvider: Error details: $e');
      debugPrint('❌ Error type: ${e.runtimeType}');
      _errorMessage = _getErrorMessage(e);
      debugPrint('❌ User-friendly message: $_errorMessage');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh analyses (pull-to-refresh)
  Future<void> refreshAnalyses() async {
    await fetchAnalyses(forceRefresh: true);
  }

  /// Get analysis by ID with real-time fetch
  Future<AnalysisModel?> getAnalysisById(String id) async {
    try {
      return await _repository.getAnalysisById(id);
    } catch (e) {
      debugPrint('❌ Error fetching analysis $id: $e');
      return null;
    }
  }

  /// Delete analysis
  Future<bool> deleteAnalysis(String id) async {
    try {
      await _repository.deleteAnalysis(id);
      _analyses.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting analysis $id: $e');
      return false;
    }
  }

  /// Toggle favorite
  Future<bool> toggleFavorite(String id) async {
    try {
      final updated = await _repository.toggleFavorite(id);
      final index = _analyses.indexWhere((a) => a.id == id);
      if (index != -1) {
        _analyses[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('❌ Error toggling favorite $id: $e');
      return false;
    }
  }

  /// Get analyses by shot type
  List<AnalysisModel> getAnalysesByShotType(String shotType) {
    return completedAnalyses
        .where((a) => a.shotClassification?.predictedShot == shotType)
        .toList();
  }

  /// Get unique shot types from data
  List<String> getUniqueShotTypes() {
    final types = <String>{};
    for (final analysis in completedAnalyses) {
      final shotType = analysis.shotClassification?.predictedShot;
      if (shotType != null && shotType.isNotEmpty) {
        types.add(shotType);
      }
    }
    return types.toList()..sort();
  }

  /// Get analyses grouped by date for charts
  Map<DateTime, List<AnalysisModel>> getAnalysesByDate() {
    final grouped = <DateTime, List<AnalysisModel>>{};

    for (final analysis in completedAnalyses) {
      final date = DateTime(
        analysis.createdAt.year,
        analysis.createdAt.month,
        analysis.createdAt.day,
      );

      grouped[date] = (grouped[date] ?? [])..add(analysis);
    }

    return grouped;
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Convert exception to user-friendly message
  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your connection.';
    } else if (errorStr.contains('timeout')) {
      return 'Request timed out. Please try again.';
    } else if (errorStr.contains('401') || errorStr.contains('unauthorized')) {
      return 'Session expired. Please login again.';
    } else if (errorStr.contains('404')) {
      return 'Data not found.';
    } else if (errorStr.contains('500') || errorStr.contains('server')) {
      return 'Server error. Please try again later.';
    } else {
      return 'Failed to load analyses. Please try again.';
    }
  }

}
