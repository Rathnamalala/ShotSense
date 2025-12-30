import '../models/analysis_model.dart';
import '../services/analysis_service.dart';

/// Analysis Repository
/// Single source of truth for all analysis data operations
/// Provides clean API for UI layer, handles caching and error management
class AnalysisRepository {
  final AnalysisService _service = AnalysisService();

  // Cache
  List<AnalysisModel>? _cachedAnalyses;
  DateTime? _lastFetch;
  static const _cacheDuration = Duration(minutes: 5);

  /// Get all analyses for current user
  /// Uses cache if available and not expired
  Future<List<AnalysisModel>> getAllAnalyses({
    int? limit,
    int? skip,
    String? shotType,
    String? status,
    String? sortBy,
    String? sortOrder,
    bool forceRefresh = false,
    String? userId,
  }) async {
    // Check cache validity
    if (!forceRefresh &&
        _cachedAnalyses != null &&
        _lastFetch != null &&
        DateTime.now().difference(_lastFetch!) < _cacheDuration &&
        limit == null &&
        skip == null &&
        shotType == null &&
        status == null) {
      return _cachedAnalyses!;
    }

    // Fetch from backend
    final analyses = await _service.getAllAnalyses(
      limit: limit,
      skip: skip,
      shotType: shotType,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
      userId: userId,
    );

    // Update cache if fetching all
    if (limit == null && skip == null && shotType == null && status == null) {
      _cachedAnalyses = analyses;
      _lastFetch = DateTime.now();
    }

    return analyses;
  }

  /// Get analysis by ID
  Future<AnalysisModel> getAnalysisById(String id) async {
    return await _service.getAnalysisById(id);
  }

  /// Delete analysis
  Future<void> deleteAnalysis(String id) async {
    await _service.deleteAnalysis(id);

    // Remove from cache
    if (_cachedAnalyses != null) {
      _cachedAnalyses!.removeWhere((a) => a.id == id);
    }
  }

  /// Toggle favorite
  Future<AnalysisModel> toggleFavorite(String id) async {
    final updated = await _service.toggleFavorite(id);

    // Update cache
    if (_cachedAnalyses != null) {
      final index = _cachedAnalyses!.indexWhere((a) => a.id == id);
      if (index != -1) {
        _cachedAnalyses![index] = updated;
      }
    }

    return updated;
  }

  /// Clear cache
  void clearCache() {
    _cachedAnalyses = null;
    _lastFetch = null;
  }

  /// Invalidate cache (force refresh on next fetch)
  void invalidateCache() {
    _lastFetch = null;
  }
}
