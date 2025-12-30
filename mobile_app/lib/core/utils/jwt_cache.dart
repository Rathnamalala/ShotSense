import 'dart:convert';
import 'package:flutter/foundation.dart';

/// JWT Token Cache
/// Caches decoded JWT payload to avoid repeated base64 decoding on main thread
class JwtCache {
  static final JwtCache _instance = JwtCache._internal();
  factory JwtCache() => _instance;
  JwtCache._internal();

  String? _cachedToken;
  Map<String, dynamic>? _cachedPayload;

  /// Get user ID from token with caching
  Future<String?> getUserIdFromToken(String? token) async {
    if (token == null) {
      _clearCache();
      return null;
    }

    // Return cached userId if token hasn't changed
    if (_cachedToken == token && _cachedPayload != null) {
      final userId = _cachedPayload!['user_id'] ?? _cachedPayload!['sub'];
      return userId as String?;
    }

    // Token changed or not cached, decode it
    try {
      final payload = _decodeToken(token);
      if (payload != null) {
        // Cache the token and payload
        _cachedToken = token;
        _cachedPayload = payload;

        final userId = payload['user_id'] ?? payload['sub'];
        return userId as String?;
      }
      return null;
    } catch (e) {
      debugPrint('❌ JwtCache: Error decoding token: $e');
      _clearCache();
      return null;
    }
  }

  /// Get full payload from token with caching
  Future<Map<String, dynamic>?> getPayloadFromToken(String? token) async {
    if (token == null) {
      _clearCache();
      return null;
    }

    // Return cached payload if token hasn't changed
    if (_cachedToken == token && _cachedPayload != null) {
      return Map<String, dynamic>.from(_cachedPayload!);
    }

    // Token changed or not cached, decode it
    try {
      final payload = _decodeToken(token);
      if (payload != null) {
        // Cache the token and payload
        _cachedToken = token;
        _cachedPayload = payload;
        return Map<String, dynamic>.from(payload);
      }
      return null;
    } catch (e) {
      debugPrint('❌ JwtCache: Error decoding token: $e');
      _clearCache();
      return null;
    }
  }

  /// Decode JWT token (private method)
  Map<String, dynamic>? _decodeToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        debugPrint('❌ JwtCache: Invalid token format (${parts.length} parts)');
        return null;
      }

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(decoded) as Map<String, dynamic>;

      return payloadMap;
    } catch (e) {
      debugPrint('❌ JwtCache: Decode error: $e');
      return null;
    }
  }

  /// Clear cache (call when user logs out)
  void clearCache() {
    _clearCache();
  }

  void _clearCache() {
    _cachedToken = null;
    _cachedPayload = null;
  }

  /// Check if token is expired
  bool isTokenExpired(String? token) {
    if (token == null) return true;

    try {
      final payload = _cachedToken == token && _cachedPayload != null
          ? _cachedPayload
          : _decodeToken(token);

      if (payload == null) return true;

      final exp = payload['exp'];
      if (exp == null) return false;

      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      debugPrint('❌ JwtCache: Error checking expiry: $e');
      return true;
    }
  }
}
