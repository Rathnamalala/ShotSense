import 'package:flutter/foundation.dart';
import '../datasources/remote/api_client.dart';
import '../datasources/local/secure_storage.dart';
import '../models/analysis_model.dart';
import '../models/gemini_feedback_model.dart';
import '../../core/constants/api_constants.dart';
import '../../core/utils/jwt_cache.dart';

class AnalysisService {
  final ApiClient _apiClient = ApiClient();

  /// Upload image for analysis
  Future<AnalysisModel> uploadAnalysis({
    required String filePath,
    String? title,
    String? description,
  }) async {
    try {
      final response = await _apiClient.uploadFile(
        ApiConstants.analysisUpload,
        filePath,
        additionalData: {
          if (title != null) 'title': title,
          if (description != null) 'description': description,
        },
        onUploadProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          debugPrint('📤 Upload Progress: $progress%');
        },
      );

      debugPrint('📥 Upload response status: ${response.statusCode}');
      debugPrint('📥 Upload response data: ${response.data}');

      final data = response.data;

      if (data == null) {
        throw Exception('Upload successful but no response data received');
      }

      // Backend response structure:
      // 201: { "success": true, "analysis_id": "...", "analysis": {...} }
      // 202: { "success": true, "analysis_id": "...", "status": "processing" }

      final Map<String, dynamic> responseMap =
          data is Map<String, dynamic> ? data : {};

      // Extract analysis_id
      final analysisId =
          responseMap['analysis_id'] ?? responseMap['id'] ?? responseMap['_id'];

      if (analysisId == null) {
        throw Exception('Could not extract analysis ID from response');
      }

      // Handle 201 CREATED (analysis completed)
      if (response.statusCode == 201 && responseMap.containsKey('analysis')) {
        debugPrint('✅ Analysis completed immediately');
        return AnalysisModel.fromJson(responseMap['analysis']);
      }

      // Handle 202 ACCEPTED (async processing)
      if (response.statusCode == 202) {
        debugPrint('✅ Analysis created with ID: $analysisId');
        debugPrint('🔄 Polling for analysis completion...');

        // Poll for completion
        return await pollAnalysisStatus(id: analysisId);
      }

      // Fallback: try to parse as analysis object
      if (responseMap.containsKey('analysis')) {
        return AnalysisModel.fromJson(responseMap['analysis']);
      }

      // If no analysis object, poll for it
      debugPrint('🔄 No analysis object in response, polling...');
      return await pollAnalysisStatus(id: analysisId);
    } catch (e) {
      debugPrint('❌ Upload analysis error: $e');
      rethrow;
    }
  }

  /// Get all analyses for current user
  /// NOTE: Backend only supports: limit (max 100), skip, status
  /// shotType, sortBy, sortOrder are handled client-side
  Future<List<AnalysisModel>> getAllAnalyses({
    int? limit,
    int? skip,
    String? shotType,
    String? status,
    String? sortBy,
    String? sortOrder,
    String? userId,
  }) async {
    try {
      // Get userId from parameter or token
      final currentUserId = userId ?? await _getUserIdFromToken();
      debugPrint('📡 AnalysisService: UserID = $currentUserId');

      if (currentUserId == null) {
        throw Exception('User ID not found');
      }

      // Backend limit is max 100, so cap it
      final backendLimit = limit != null ? (limit > 100 ? 100 : limit) : null;

      debugPrint(
          '📡 AnalysisService: Requesting limit=$backendLimit, skip=$skip, status=$status');

      final response = await _apiClient.get(
        ApiConstants.analysesList(currentUserId),
        queryParameters: {
          if (backendLimit != null) 'limit': backendLimit,
          if (skip != null) 'skip': skip,
          if (status != null) 'status': status,
          // NOTE: Backend doesn't support shotType, sortBy, sortOrder yet
          // These will be filtered/sorted client-side
        },
      );

      debugPrint('✅ AnalysisService: Response status = ${response.statusCode}');
      debugPrint(
          '✅ AnalysisService: Response data type = ${response.data.runtimeType}');

      final List<dynamic> data = response.data['analyses'] ?? response.data;
      debugPrint('✅ AnalysisService: Parsing ${data.length} analyses');

      return data.map((json) => AnalysisModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('❌ AnalysisService: Error = $e');
      debugPrint('❌ AnalysisService: Type = ${e.runtimeType}');
      rethrow;
    }
  }

  /// Get analysis by ID
  Future<AnalysisModel> getAnalysisById(String id) async {
    try {
      final response = await _apiClient.get(ApiConstants.analysisById(id));

      debugPrint('📥 Get analysis response: ${response.data}');

      // Backend wraps analysis in response object
      final data = response.data;
      if (data == null) {
        throw Exception('No data received from server');
      }

      // Extract analysis from wrapper
      if (data is Map<String, dynamic> && data.containsKey('analysis')) {
        return AnalysisModel.fromJson(data['analysis']);
      }

      // Fallback: try to parse directly
      return AnalysisModel.fromJson(data);
    } catch (e) {
      debugPrint('❌ Get analysis by ID error: $e');
      rethrow;
    }
  }

  /// Delete analysis
  Future<void> deleteAnalysis(String id) async {
    try {
      await _apiClient.delete(ApiConstants.analysisById(id));
    } catch (e) {
      debugPrint('❌ Delete analysis error: $e');
      rethrow;
    }
  }

  /// Toggle favorite status
  Future<AnalysisModel> toggleFavorite(String id) async {
    try {
      final response = await _apiClient.post(ApiConstants.toggleFavorite(id));

      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('analysis')) {
        return AnalysisModel.fromJson(data['analysis']);
      }

      return AnalysisModel.fromJson(data);
    } catch (e) {
      debugPrint('❌ Toggle favorite error: $e');
      rethrow;
    }
  }

  /// Rate analysis
  Future<AnalysisModel> rateAnalysis({
    required String id,
    required int rating,
    String? feedback,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.rateAnalysis(id),
        data: {
          'rating': rating,
          if (feedback != null) 'feedback': feedback,
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('analysis')) {
        return AnalysisModel.fromJson(data['analysis']);
      }

      return AnalysisModel.fromJson(data);
    } catch (e) {
      debugPrint('❌ Rate analysis error: $e');
      rethrow;
    }
  }

  /// Get Gemini AI feedback for analysis
  Future<GeminiFeedbackModel> getGeminiFeedback(String id) async {
    try {
      final response = await _apiClient.get(ApiConstants.geminiFeedback(id));
      return GeminiFeedbackModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Get Gemini feedback error: $e');
      rethrow;
    }
  }

  /// Regenerate Gemini feedback
  Future<GeminiFeedbackModel> regenerateGeminiFeedback(String id) async {
    try {
      final response = await _apiClient.post(ApiConstants.geminiFeedback(id));
      return GeminiFeedbackModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Regenerate Gemini feedback error: $e');
      rethrow;
    }
  }

  /// Get analysis image URL
  String getAnalysisImageUrl(String id) {
    return '${ApiConstants.baseUrl}${ApiConstants.analysisImage(id)}';
  }

  /// Poll analysis status until completion
  /// Uses async/await properly to avoid blocking the UI thread
  Future<AnalysisModel> pollAnalysisStatus({
    required String id,
    Duration pollInterval = const Duration(seconds: 2),
    Duration timeout = const Duration(minutes: 2), // Reduced from 5 to 2 minutes
  }) async {
    final startTime = DateTime.now();
    int attemptCount = 0;
    const maxAttempts = 60; // Maximum 60 attempts (2 minutes with 2-second intervals)

    while (attemptCount < maxAttempts) {
      try {
        // Delay first to avoid immediate polling after upload
        if (attemptCount > 0) {
          await Future.delayed(pollInterval);
        }

        final analysis = await getAnalysisById(id);

        // Check if completed or failed
        if (analysis.isCompleted || analysis.isFailed) {
          debugPrint('✅ Analysis polling completed after $attemptCount attempts');
          return analysis;
        }

        // Check timeout
        if (DateTime.now().difference(startTime) > timeout) {
          throw TimeoutException('Analysis processing timeout after ${timeout.inSeconds} seconds');
        }

        attemptCount++;
        debugPrint('🔄 Polling attempt $attemptCount - Status: ${analysis.status}');
      } catch (e) {
        if (e is TimeoutException) {
          rethrow;
        }
        debugPrint('❌ Poll analysis status error (attempt $attemptCount): $e');
        // Don't rethrow immediately, allow retry
        attemptCount++;
        if (attemptCount >= maxAttempts) {
          rethrow;
        }
      }
    }

    throw TimeoutException('Analysis polling exceeded maximum attempts ($maxAttempts)');
  }

  // Helper to get user ID from JWT token (with caching)
  Future<String?> _getUserIdFromToken() async {
    try {
      final storage = SecureStorageService();
      final token = await storage.getAccessToken();

      if (token == null) return null;

      // Use cached JWT decoder to avoid repeated base64 decoding
      final jwtCache = JwtCache();
      return await jwtCache.getUserIdFromToken(token);
    } catch (e) {
      debugPrint('Error getting user ID from token: $e');
      return null;
    }
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}
