import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/services/analysis_service.dart' hide TimeoutException;
import '../../data/datasources/remote/api_client.dart';
import '../../data/datasources/local/secure_storage.dart';
import '../../data/models/analysis_model.dart';
import '../../data/models/gemini_feedback_model.dart';
import '../../core/constants/api_constants.dart';
import '../../core/utils/jwt_cache.dart';

/// Analysis Provider
/// Manages cricket shot analysis operations
class AnalysisProvider with ChangeNotifier {
  final AnalysisService _analysisService = AnalysisService();
  final ApiClient _apiClient = ApiClient();

  // State
  List<AnalysisModel> _analyses = [];
  AnalysisModel? _currentAnalysis;
  GeminiFeedbackModel? _currentFeedback;
  bool _isLoading = false;
  bool _isUploading = false;
  bool _isFetchingFeedback = false;
  double _uploadProgress = 0.0;
  String? _errorMessage;

  // Analysis status: 'idle', 'uploading', 'analyzing', 'completed', 'error'
  String _analysisStatus = 'idle';
  int _analysisProgress = 0; // 0-100 for analysis steps (30%, 60%, 90%)

  // Getters
  List<AnalysisModel> get analyses => _analyses;
  AnalysisModel? get currentAnalysis => _currentAnalysis;
  GeminiFeedbackModel? get currentFeedback => _currentFeedback;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  bool get isFetchingFeedback => _isFetchingFeedback;
  double get uploadProgress => _uploadProgress;
  String? get errorMessage => _errorMessage;
  String get analysisStatus => _analysisStatus;
  int get analysisProgress => _analysisProgress;

  /// Upload image for analysis
  Future<AnalysisModel?> uploadImage({
    required File imageFile,
    String? title,
    String? description,
  }) async {
    // Set status to uploading
    _analysisStatus = 'uploading';
    _isUploading = true;
    _uploadProgress = 0.0;
    _analysisProgress = 0;
    _clearError();
    notifyListeners();

    try {
      debugPrint('📤 Starting upload for file: ${imageFile.path}');

      // Use AnalysisService which handles 201 vs 202 responses and polling
      final analysis = await _analysisService.uploadAnalysis(
        filePath: imageFile.path,
        title: title,
        description: description,
      );

      debugPrint(
          '✅ Analysis received: ID=${analysis.id}, Score=${analysis.overallScore}, Status=${analysis.status}');

      // If backend returns 202, it will poll internally
      // We simulate progress steps for better UX
      if (!analysis.isCompleted) {
        // Set status to analyzing
        _analysisStatus = 'analyzing';
        _isUploading = false;
        _uploadProgress = 1.0;
        notifyListeners();

        // Simulate analysis steps (30%, 60%, 90%)
        await _simulateAnalysisProgress(analysis.id);
      } else {
        // Analysis completed immediately (201 response)
        _analysisStatus = 'completed';
        _analysisProgress = 100;
        _isUploading = false;
        _uploadProgress = 1.0;
        notifyListeners();
      }

      _currentAnalysis = analysis;

      // Add to list if not already present
      if (!_analyses.any((a) => a.id == analysis.id)) {
        _analyses.insert(0, analysis);
      }

      return analysis;
    } on FileTooLargeException catch (e) {
      _analysisStatus = 'error';
      _setError(e.message);
      _isUploading = false;
      _uploadProgress = 0.0;
      _analysisProgress = 0;
      notifyListeners();
      return null;
    } on NetworkException catch (e) {
      _analysisStatus = 'error';
      _setError(e.message);
      _isUploading = false;
      _uploadProgress = 0.0;
      _analysisProgress = 0;
      notifyListeners();
      return null;
    } catch (e) {
      _analysisStatus = 'error';
      _setError('Failed to upload image: $e');
      _isUploading = false;
      _uploadProgress = 0.0;
      _analysisProgress = 0;
      debugPrint('❌ Upload error: $e');
      notifyListeners();
      return null;
    }
  }

  /// Simulate analysis progress steps for better UX
  Future<void> _simulateAnalysisProgress(String analysisId) async {
    // Step 1: Image preprocessing (30%)
    _analysisProgress = 30;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));

    // Step 2: Technique scoring (60%)
    _analysisProgress = 60;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));

    // Step 3: Generating recommendations (90%)
    _analysisProgress = 90;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));

    // Complete
    _analysisStatus = 'completed';
    _analysisProgress = 100;
    notifyListeners();
  }

  /// Fetch analysis by ID
  Future<AnalysisModel?> fetchAnalysis(String analysisId) async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      debugPrint('🔍 Fetching analysis: $analysisId');
      final response = await _apiClient.get(
        ApiConstants.analysisDetail(analysisId),
      );

      debugPrint('📦 Fetch Response: ${response.data}');
      final analysis = AnalysisModel.fromJson(response.data['analysis']);
      debugPrint(
          '✅ Fetched Analysis: ID=${analysis.id}, Score=${analysis.overallScore}');
      _currentAnalysis = analysis;

      // Update in list
      final index = _analyses.indexWhere((a) => a.id == analysisId);
      if (index != -1) {
        _analyses[index] = analysis;
      } else {
        _analyses.insert(0, analysis);
      }

      _isLoading = false;
      notifyListeners();

      return analysis;
    } catch (e) {
      _setError('Failed to fetch analysis');
      _isLoading = false;
      debugPrint('Fetch analysis error: $e');
      notifyListeners();
      return null;
    }
  }

  /// Fetch all analyses
  Future<void> fetchAnalyses({
    int page = 1,
    int limit = 20,
    String? status,
    String? userId,
  }) async {
    debugPrint('🔄 AnalysisProvider: Starting fetchAnalyses...');
    debugPrint('🔑 AnalysisProvider: Provided User ID = $userId');
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      // Get userId from token if not provided
      final currentUserId = userId ?? await _getUserIdFromToken();
      debugPrint('🔑 AnalysisProvider: Final User ID = $currentUserId');

      if (currentUserId == null || currentUserId.isEmpty) {
        throw Exception('User ID not found. Please ensure you are logged in.');
      }

      final endpoint = ApiConstants.analysesList(currentUserId);
      debugPrint('🌐 AnalysisProvider: Calling endpoint: $endpoint');

      final response = await _apiClient.get(
        endpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
        },
      );

      debugPrint('✅ AnalysisProvider: Response received');
      debugPrint(
          '📦 AnalysisProvider: Response data keys: ${response.data.keys}');

      final analysesList = (response.data['analyses'] as List)
          .map((json) => AnalysisModel.fromJson(json))
          .toList();

      debugPrint('✅ AnalysisProvider: Parsed ${analysesList.length} analyses');

      if (page == 1) {
        _analyses = analysesList;
      } else {
        _analyses.addAll(analysesList);
      }

      _isLoading = false;
      debugPrint('✅ AnalysisProvider: Total analyses now: ${_analyses.length}');
      notifyListeners();
    } catch (e, stackTrace) {
      _setError('Failed to fetch analyses');
      _isLoading = false;
      debugPrint('❌ Fetch analyses error: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      notifyListeners();
    }
  }

  // Helper to get user ID from JWT token (with caching)
  Future<String?> _getUserIdFromToken() async {
    try {
      final storage = SecureStorageService();
      final token = await storage.getAccessToken();

      if (token == null) {
        debugPrint('❌ _getUserIdFromToken: No token found in secure storage');
        return null;
      }

      // Use cached JWT decoder to avoid repeated base64 decoding
      final jwtCache = JwtCache();
      final userId = await jwtCache.getUserIdFromToken(token);

      if (userId != null) {
        debugPrint('✅ _getUserIdFromToken: Extracted user_id = $userId');
      } else {
        debugPrint('❌ _getUserIdFromToken: Failed to extract user_id');
      }

      return userId;
    } catch (e, stackTrace) {
      debugPrint('❌ Error getting user ID from token: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      return null;
    }
  }

  /// Fetch Gemini AI feedback for an analysis
  Future<GeminiFeedbackModel?> fetchGeminiFeedback(String analysisId) async {
    _isFetchingFeedback = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.get(
        ApiConstants.geminiFeedback(analysisId),
      );

      final feedback = GeminiFeedbackModel.fromJson(response.data['feedback']);
      _currentFeedback = feedback;

      _isFetchingFeedback = false;
      notifyListeners();

      return feedback;
    } on TimeoutException catch (e) {
      _setError('Gemini AI is taking longer than expected. Please try again.');
      _isFetchingFeedback = false;
      debugPrint('Gemini feedback timeout: $e');
      notifyListeners();
      return null;
    } catch (e) {
      _setError('Failed to fetch AI feedback');
      _isFetchingFeedback = false;
      debugPrint('Fetch Gemini feedback error: $e');
      notifyListeners();
      return null;
    }
  }

  /// Delete analysis
  Future<bool> deleteAnalysis(String analysisId) async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      await _apiClient.delete(
        ApiConstants.analysisDetail(analysisId),
      );

      // Remove from list
      _analyses.removeWhere((a) => a.id == analysisId);

      // Clear current if it's the deleted one
      if (_currentAnalysis?.id == analysisId) {
        _currentAnalysis = null;
        _currentFeedback = null;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete analysis');
      _isLoading = false;
      debugPrint('Delete analysis error: $e');
      notifyListeners();
      return false;
    }
  }

  /// Toggle favorite status
  Future<bool> toggleFavorite(String analysisId) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.toggleFavorite(analysisId),
      );

      final updatedAnalysis = AnalysisModel.fromJson(response.data['analysis']);

      // Update in list
      final index = _analyses.indexWhere((a) => a.id == analysisId);
      if (index != -1) {
        _analyses[index] = updatedAnalysis;
      }

      // Update current
      if (_currentAnalysis?.id == analysisId) {
        _currentAnalysis = updatedAnalysis;
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Toggle favorite error: $e');
      return false;
    }
  }

  /// Rate analysis
  Future<bool> rateAnalysis(String analysisId, int rating) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.rateAnalysis(analysisId),
        data: {'rating': rating},
      );

      final updatedAnalysis = AnalysisModel.fromJson(response.data['analysis']);

      // Update in list
      final index = _analyses.indexWhere((a) => a.id == analysisId);
      if (index != -1) {
        _analyses[index] = updatedAnalysis;
      }

      // Update current
      if (_currentAnalysis?.id == analysisId) {
        _currentAnalysis = updatedAnalysis;
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Rate analysis error: $e');
      return false;
    }
  }

  /// Add note to analysis
  Future<bool> addNote(String analysisId, String note) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.analysisDetail(analysisId),
        data: {'user_notes': note},
      );

      final updatedAnalysis = AnalysisModel.fromJson(response.data['analysis']);

      // Update in list
      final index = _analyses.indexWhere((a) => a.id == analysisId);
      if (index != -1) {
        _analyses[index] = updatedAnalysis;
      }

      // Update current
      if (_currentAnalysis?.id == analysisId) {
        _currentAnalysis = updatedAnalysis;
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Add note error: $e');
      return false;
    }
  }

  /// Poll analysis status (for processing analyses)
  Future<void> pollAnalysisStatus(String analysisId) async {
    try {
      final analysis = await fetchAnalysis(analysisId);
      if (analysis != null && analysis.isCompleted) {
        // Analysis completed, stop polling
        return;
      }
    } catch (e) {
      debugPrint('Poll status error: $e');
    }
  }

  /// Set current analysis
  void setCurrentAnalysis(AnalysisModel? analysis) {
    _currentAnalysis = analysis;
    _currentFeedback = null; // Clear feedback when changing analysis
    notifyListeners();
  }

  /// Clear current analysis
  void clearCurrentAnalysis() {
    _currentAnalysis = null;
    _currentFeedback = null;
    notifyListeners();
  }

  /// Reset analysis status (call before starting new upload)
  void resetAnalysisStatus() {
    _analysisStatus = 'idle';
    _analysisProgress = 0;
    _uploadProgress = 0.0;
    _isUploading = false;
    _clearError();
    notifyListeners();
  }

  /// Get analysis image URL
  String getAnalysisImageUrl(String analysisId) {
    return _analysisService.getAnalysisImageUrl(analysisId);
  }

  /// Refresh analyses list
  Future<void> refreshAnalyses() async {
    await fetchAnalyses(page: 1);
  }

  // Private helper methods
  void _setError(String? error) {
    _errorMessage = error;
    // Don't call notifyListeners here - let caller decide
  }

  void _clearError() {
    _errorMessage = null;
    // Don't call notifyListeners here - let caller decide
  }
}
