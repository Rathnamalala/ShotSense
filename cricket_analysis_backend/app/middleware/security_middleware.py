"""
Enterprise Security Middleware for Cricket Analysis Backend
"""

import os
import time
import logging
from collections import defaultdict
from datetime import datetime, timedelta
from flask import request, redirect, jsonify, current_app, g
from functools import wraps
from werkzeug.exceptions import TooManyRequests
import redis
from typing import Dict, Any, Optional

logger = logging.getLogger(__name__)


class SecurityMiddleware:
    """Enterprise-grade security middleware with comprehensive protection"""
    
    def __init__(self, app=None):
        self.app = app
        self.redis_client = None
        self.memory_store = defaultdict(list)  # Fallback for development
        if app:
            self.init_app(app)
    
    def init_app(self, app):
        """Initialize security middleware with Flask app"""
        # Initialize Redis for production rate limiting
        self._init_redis(app)
        
        app.before_request(self.security_checks)
        app.after_request(self.add_security_headers)
    
    def _init_redis(self, app):
        """Initialize Redis connection for rate limiting"""
        try:
            if not app.config.get('TESTING'):
                redis_url = app.config.get('REDIS_URL', 'redis://localhost:6379/1')
                self.redis_client = redis.from_url(redis_url, decode_responses=True)
                self.redis_client.ping()
                logger.info("Redis connected for security middleware")
        except Exception as e:
            logger.warning(f"Redis not available, using memory-based rate limiting: {e}")
            self.redis_client = None
    
    def security_checks(self):
        """Comprehensive security checks before request processing"""
        # Skip security checks for health endpoints
        if request.endpoint in ['health.health_check', 'health.system_info']:
            return
        
        # 1. HTTPS Enforcement
        https_result = self._enforce_https()
        if https_result:
            return https_result
        
        # 2. Rate Limiting - DISABLED FOR DEVELOPMENT
        # rate_limit_result = self._check_rate_limits()
        # if rate_limit_result:
        #     return rate_limit_result
        
        # 3. Request Size Validation
        size_result = self._validate_request_size()
        if size_result:
            return size_result
        
        # 4. Suspicious Activity Detection
        self._detect_suspicious_activity()
    
    def _enforce_https(self):
        """Enforce HTTPS in production environments"""
        # Skip HTTPS enforcement in development/testing
        is_development = (
            current_app.config.get('TESTING') or 
            current_app.config.get('DEBUG') or
            os.environ.get('FLASK_ENV') == 'development' or
            current_app.config.get('ENV') == 'development'
        )
        
        if is_development:
            return None
        
        # Check if request is secure
        if not request.is_secure and request.headers.get('X-Forwarded-Proto') != 'https':
            logger.warning(f"Insecure HTTP request blocked from {request.remote_addr}")
            
            # Redirect HTTP to HTTPS for GET requests
            if request.method == 'GET':
                secure_url = request.url.replace('http://', 'https://')
                return redirect(secure_url, code=301)
            else:
                # For non-GET requests, return error
                return jsonify({
                    'success': False,
                    'error': 'HTTPS required',
                    'message': 'This endpoint requires a secure HTTPS connection'
                }), 400
        
        return None
    
    def _check_rate_limits(self):
        """Advanced rate limiting with multiple tiers - DISABLED FOR DEVELOPMENT"""
        # RATE LIMITING COMPLETELY DISABLED FOR DEVELOPMENT
        logger.debug("Rate limiting disabled in SecurityMiddleware")
        return None
    
    def _is_rate_limited(self, client_ip: str, limit_type: str, config: Dict[str, int]) -> bool:
        """Check if client is rate limited"""
        key = f"rate_limit:{limit_type}:{client_ip}"
        current_time = int(time.time())
        window_start = current_time - config['window']
        
        try:
            if self.redis_client:
                # Redis-based rate limiting
                pipe = self.redis_client.pipeline()
                
                # Remove old entries
                pipe.zremrangebyscore(key, 0, window_start)
                
                # Count current requests
                pipe.zcard(key)
                
                # Add current request
                pipe.zadd(key, {str(current_time): current_time})
                
                # Set expiration
                pipe.expire(key, config['window'])
                
                results = pipe.execute()
                request_count = results[1]
                
                return request_count >= config['requests']
            else:
                # Memory-based rate limiting (development only)
                if key not in self.memory_store:
                    self.memory_store[key] = []
                
                # Remove old requests
                self.memory_store[key] = [
                    req_time for req_time in self.memory_store[key] 
                    if req_time > window_start
                ]
                
                # Add current request
                self.memory_store[key].append(current_time)
                
                return len(self.memory_store[key]) > config['requests']
                
        except Exception as e:
            logger.error(f"Rate limiting error: {e}")
            return False  # Allow request on error
    
    def _validate_request_size(self):
        """Validate request size to prevent DOS attacks"""
        max_content_length = current_app.config.get('MAX_CONTENT_LENGTH', 16 * 1024 * 1024)  # 16MB
        
        if request.content_length and request.content_length > max_content_length:
            logger.warning(f"Request too large: {request.content_length} bytes from {self._get_client_ip()}")
            
            return jsonify({
                'success': False,
                'error': 'Request too large',
                'message': f'Request size exceeds maximum allowed: {max_content_length // (1024*1024)}MB'
            }), 413
        
        return None
    
    def _detect_suspicious_activity(self):
        """Detect and log suspicious activities"""
        client_ip = self._get_client_ip()
        user_agent = request.headers.get('User-Agent', '')
        
        # Store client info for analysis
        g.client_info = {
            'ip': client_ip,
            'user_agent': user_agent,
            'timestamp': datetime.utcnow(),
            'endpoint': request.endpoint,
            'method': request.method
        }
        
        # Check for suspicious patterns
        suspicious_patterns = [
            'sqlmap', 'nikto', 'nmap', 'dirb', 'gobuster', 
            'burp', 'owasp', 'scanner', 'exploit'
        ]
        
        if any(pattern in user_agent.lower() for pattern in suspicious_patterns):
            logger.warning(f"Suspicious user agent detected: {user_agent} from {client_ip}")
    
    def _get_client_ip(self) -> str:
        """Get real client IP considering proxies"""
        # Check for X-Forwarded-For header (load balancers, proxies)
        if request.headers.get('X-Forwarded-For'):
            return request.headers.get('X-Forwarded-For').split(',')[0].strip()
        
        # Check for X-Real-IP header (nginx)
        if request.headers.get('X-Real-IP'):
            return request.headers.get('X-Real-IP')
        
        # Fallback to remote_addr
        return request.remote_addr or '127.0.0.1'
    
    def add_security_headers(self, response):
        """Add comprehensive security headers to all responses"""
        # Get configured security headers
        security_headers = current_app.config.get('SECURITY_HEADERS', {})
        
        # Enhanced security headers
        enhanced_headers = {
            'Strict-Transport-Security': 'max-age=31536000; includeSubDomains; preload',
            'X-Content-Type-Options': 'nosniff',
            'X-Frame-Options': 'DENY',
            'X-XSS-Protection': '1; mode=block',
            'Referrer-Policy': 'strict-origin-when-cross-origin',
            'Permissions-Policy': 'camera=(), microphone=(), geolocation=()',
            'Content-Security-Policy': (
                "default-src 'self'; "
                "script-src 'self' 'unsafe-inline' 'unsafe-eval'; "
                "style-src 'self' 'unsafe-inline'; "
                "img-src 'self' data: blob:; "
                "font-src 'self' data:; "
                "connect-src 'self'; "
                "media-src 'self'; "
                "object-src 'none'; "
                "base-uri 'self'; "
                "form-action 'self'"
            ),
            'Cache-Control': 'no-store, no-cache, must-revalidate, max-age=0',
            'Pragma': 'no-cache',
            'Expires': '0'
        }
        
        # Merge configured headers with enhanced headers
        all_headers = {**enhanced_headers, **security_headers}
        
        for header, value in all_headers.items():
            response.headers[header] = value
        
        # Remove server information
        response.headers.pop('Server', None)
        response.headers['X-Powered-By'] = 'Cricket Analysis API'
        
        return response


def require_https(f):
    """Decorator to require HTTPS for specific endpoints"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if not current_app.config.get('TESTING') and not current_app.config.get('DEBUG'):
            if not request.is_secure and request.headers.get('X-Forwarded-Proto') != 'https':
                return jsonify({
                    'success': False,
                    'error': 'HTTPS required',
                    'message': 'This endpoint requires a secure HTTPS connection'
                }), 400
        return f(*args, **kwargs)
    return decorated_function


def rate_limit_by_ip(max_requests=100, window=3600):
    """
    Advanced rate limiting decorator by IP address - DISABLED FOR DEVELOPMENT
    
    Args:
        max_requests: Maximum requests allowed
        window: Time window in seconds
    """
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            # RATE LIMITING COMPLETELY DISABLED FOR DEVELOPMENT
            logger.debug(f"Rate limiting disabled for {f.__name__}")
            return f(*args, **kwargs)
        
        return decorated_function
    return decorator