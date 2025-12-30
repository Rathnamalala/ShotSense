"""
Advanced Caching Service for Performance Optimization
"""

import logging
import json
import pickle
import hashlib
import time
from datetime import datetime, timedelta
from typing import Dict, Any, Optional, Callable, Union, List
from functools import wraps
from flask import current_app
import redis

logger = logging.getLogger(__name__)


class CachingService:
    """Enterprise caching service with multiple cache levels"""
    
    def __init__(self):
        self.redis_client = None
        self.memory_cache = {}
        self.cache_stats = {
            'hits': 0,
            'misses': 0,
            'errors': 0
        }
        self._init_redis()
    
    def _init_redis(self):
        """Initialize Redis connection"""
        try:
            # Check if we're in an app context
            if current_app:
                redis_url = current_app.config.get('REDIS_URL', 'redis://localhost:6379/0')
            else:
                redis_url = 'redis://localhost:6379/0'
            
            self.redis_client = redis.from_url(redis_url, decode_responses=True)
            self.redis_client.ping()
            logger.info("Redis connected for caching service")
        except RuntimeError:
            # No app context available yet
            self.redis_client = None
        except Exception as e:
            logger.warning(f"Redis not available for caching, using memory cache only: {e}")
            self.redis_client = None
    
    def ensure_redis_connection(self):
        """Ensure Redis connection is initialized if not already done"""
        if self.redis_client is None:
            self._init_redis()
    
    def get(self, key: str, default=None) -> Any:
        """
        Get value from cache with fallback hierarchy
        
        Args:
            key: Cache key
            default: Default value if not found
            
        Returns:
            Cached value or default
        """
        try:
            # Ensure Redis connection is available
            self.ensure_redis_connection()
            
            # Try memory cache first (fastest)
            if key in self.memory_cache:
                entry = self.memory_cache[key]
                if entry['expires'] > time.time():
                    self.cache_stats['hits'] += 1
                    logger.debug(f"Memory cache hit for key: {key}")
                    return entry['value']
                else:
                    # Remove expired entry
                    del self.memory_cache[key]
            
            # Try Redis cache
            if self.redis_client:
                try:
                    cached_data = self.redis_client.get(f"cache:{key}")
                    if cached_data:
                        value = json.loads(cached_data)
                        self.cache_stats['hits'] += 1
                        
                        # Also store in memory cache for faster next access
                        self._set_memory_cache(key, value, ttl=300)  # 5 minutes in memory
                        
                        logger.debug(f"Redis cache hit for key: {key}")
                        return value
                except Exception as e:
                    logger.error(f"Error reading from Redis cache: {e}")
            
            self.cache_stats['misses'] += 1
            return default
            
        except Exception as e:
            logger.error(f"Error getting cache value: {e}")
            self.cache_stats['errors'] += 1
            return default
    
    def set(self, key: str, value: Any, ttl: int = 3600) -> bool:
        """
        Set value in cache with TTL
        
        Args:
            key: Cache key
            value: Value to cache
            ttl: Time to live in seconds
            
        Returns:
            True if successful
        """
        try:
            # Set in Redis
            if self.redis_client:
                try:
                    serialized_value = json.dumps(value, default=self._json_serializer)
                    self.redis_client.setex(f"cache:{key}", ttl, serialized_value)
                    logger.debug(f"Set Redis cache for key: {key}, TTL: {ttl}")
                except Exception as e:
                    logger.error(f"Error setting Redis cache: {e}")
            
            # Set in memory cache (with shorter TTL to prevent memory issues)
            memory_ttl = min(ttl, 1800)  # Max 30 minutes in memory
            self._set_memory_cache(key, value, memory_ttl)
            
            return True
            
        except Exception as e:
            logger.error(f"Error setting cache value: {e}")
            self.cache_stats['errors'] += 1
            return False
    
    def delete(self, key: str) -> bool:
        """Delete key from all cache levels"""
        try:
            success = True
            
            # Delete from memory cache
            if key in self.memory_cache:
                del self.memory_cache[key]
            
            # Delete from Redis
            if self.redis_client:
                try:
                    self.redis_client.delete(f"cache:{key}")
                except Exception as e:
                    logger.error(f"Error deleting from Redis cache: {e}")
                    success = False
            
            logger.debug(f"Deleted cache key: {key}")
            return success
            
        except Exception as e:
            logger.error(f"Error deleting cache key: {e}")
            return False
    
    def clear_pattern(self, pattern: str) -> int:
        """
        Clear all cache keys matching a pattern
        
        Args:
            pattern: Pattern to match (e.g., "user:*", "analytics:*")
            
        Returns:
            Number of keys deleted
        """
        try:
            deleted_count = 0
            
            # Clear from memory cache
            keys_to_delete = []
            for key in self.memory_cache:
                if self._matches_pattern(key, pattern):
                    keys_to_delete.append(key)
            
            for key in keys_to_delete:
                del self.memory_cache[key]
                deleted_count += 1
            
            # Clear from Redis
            if self.redis_client:
                try:
                    redis_pattern = f"cache:{pattern}"
                    redis_keys = self.redis_client.keys(redis_pattern)
                    if redis_keys:
                        self.redis_client.delete(*redis_keys)
                        deleted_count += len(redis_keys)
                except Exception as e:
                    logger.error(f"Error clearing Redis cache pattern: {e}")
            
            logger.info(f"Cleared {deleted_count} cache keys matching pattern: {pattern}")
            return deleted_count
            
        except Exception as e:
            logger.error(f"Error clearing cache pattern: {e}")
            return 0
    
    def get_stats(self) -> Dict[str, Any]:
        """Get cache statistics"""
        try:
            total_requests = self.cache_stats['hits'] + self.cache_stats['misses']
            hit_rate = (self.cache_stats['hits'] / total_requests * 100) if total_requests > 0 else 0
            
            stats = {
                'hits': self.cache_stats['hits'],
                'misses': self.cache_stats['misses'],
                'errors': self.cache_stats['errors'],
                'hit_rate': round(hit_rate, 2),
                'memory_cache_size': len(self.memory_cache),
                'redis_available': self.redis_client is not None
            }
            
            # Add Redis stats if available
            if self.redis_client:
                try:
                    redis_info = self.redis_client.info('memory')
                    stats['redis_memory_used'] = redis_info.get('used_memory_human', 'N/A')
                    stats['redis_keys'] = self.redis_client.dbsize()
                except Exception as e:
                    logger.error(f"Error getting Redis stats: {e}")
            
            return stats
            
        except Exception as e:
            logger.error(f"Error getting cache stats: {e}")
            return {}
    
    def _set_memory_cache(self, key: str, value: Any, ttl: int):
        """Set value in memory cache with expiration"""
        self.memory_cache[key] = {
            'value': value,
            'expires': time.time() + ttl
        }
        
        # Clean up expired entries periodically
        if len(self.memory_cache) % 100 == 0:  # Every 100 entries
            self._cleanup_memory_cache()
    
    def _cleanup_memory_cache(self):
        """Remove expired entries from memory cache"""
        current_time = time.time()
        expired_keys = [
            key for key, entry in self.memory_cache.items()
            if entry['expires'] <= current_time
        ]
        
        for key in expired_keys:
            del self.memory_cache[key]
        
        if expired_keys:
            logger.debug(f"Cleaned up {len(expired_keys)} expired memory cache entries")
    
    def _matches_pattern(self, key: str, pattern: str) -> bool:
        """Simple pattern matching for cache keys"""
        if '*' in pattern:
            prefix = pattern.replace('*', '')
            return key.startswith(prefix)
        return key == pattern
    
    def _json_serializer(self, obj):
        """Custom JSON serializer for complex objects"""
        if isinstance(obj, datetime):
            return obj.isoformat()
        elif hasattr(obj, 'to_dict'):
            return obj.to_dict()
        elif hasattr(obj, '__dict__'):
            return obj.__dict__
        else:
            return str(obj)


# Cache decorators for common use cases

def cache_result(ttl: int = 3600, key_prefix: str = ''):
    """
    Decorator to cache function results
    
    Args:
        ttl: Time to live in seconds
        key_prefix: Prefix for cache key
    """
    def decorator(func: Callable) -> Callable:
        @wraps(func)
        def wrapper(*args, **kwargs):
            # Generate cache key from function name and arguments
            func_name = func.__name__
            args_str = str(args) + str(sorted(kwargs.items()))
            key_hash = hashlib.md5(args_str.encode()).hexdigest()[:10]
            cache_key = f"{key_prefix}:{func_name}:{key_hash}" if key_prefix else f"{func_name}:{key_hash}"
            
            # Try to get from cache
            cached_result = caching_service.get(cache_key)
            if cached_result is not None:
                logger.debug(f"Cache hit for function: {func_name}")
                return cached_result
            
            # Execute function and cache result
            result = func(*args, **kwargs)
            caching_service.set(cache_key, result, ttl)
            logger.debug(f"Cached result for function: {func_name}")
            
            return result
        
        # Add cache management methods to the function
        wrapper.cache_clear = lambda: caching_service.clear_pattern(f"{key_prefix}:{func_name}:*" if key_prefix else f"{func_name}:*")
        wrapper.cache_key_prefix = f"{key_prefix}:{func_name}" if key_prefix else func_name
        
        return wrapper
    return decorator


def cache_user_data(ttl: int = 1800):
    """
    Decorator specifically for caching user-specific data
    
    Args:
        ttl: Time to live in seconds (default 30 minutes)
    """
    def decorator(func: Callable) -> Callable:
        @wraps(func)
        def wrapper(*args, **kwargs):
            # Extract user_id from arguments (assumed to be first argument or in kwargs)
            user_id = None
            if args:
                user_id = str(args[0])
            elif 'user_id' in kwargs:
                user_id = str(kwargs['user_id'])
            
            if not user_id:
                # If no user_id found, execute without caching
                return func(*args, **kwargs)
            
            # Generate cache key
            func_name = func.__name__
            other_args = str(args[1:]) + str(sorted(kwargs.items()))
            args_hash = hashlib.md5(other_args.encode()).hexdigest()[:8]
            cache_key = f"user:{user_id}:{func_name}:{args_hash}"
            
            # Try to get from cache
            cached_result = caching_service.get(cache_key)
            if cached_result is not None:
                logger.debug(f"User cache hit: {func_name} for user {user_id}")
                return cached_result
            
            # Execute function and cache result
            result = func(*args, **kwargs)
            caching_service.set(cache_key, result, ttl)
            logger.debug(f"Cached user data: {func_name} for user {user_id}")
            
            return result
        
        # Add method to clear user-specific cache
        wrapper.cache_clear_user = lambda user_id: caching_service.clear_pattern(f"user:{user_id}:{func.__name__}:*")
        wrapper.cache_clear_all = lambda: caching_service.clear_pattern(f"user:*:{func.__name__}:*")
        
        return wrapper
    return decorator


def cache_analytics_data(ttl: int = 3600):
    """
    Decorator for caching analytics data with automatic invalidation
    
    Args:
        ttl: Time to live in seconds (default 1 hour)
    """
    def decorator(func: Callable) -> Callable:
        @wraps(func)
        def wrapper(*args, **kwargs):
            # Generate cache key for analytics
            func_name = func.__name__
            args_str = str(args) + str(sorted(kwargs.items()))
            key_hash = hashlib.md5(args_str.encode()).hexdigest()[:10]
            cache_key = f"analytics:{func_name}:{key_hash}"
            
            # Try to get from cache
            cached_result = caching_service.get(cache_key)
            if cached_result is not None:
                logger.debug(f"Analytics cache hit: {func_name}")
                return cached_result
            
            # Execute function and cache result
            result = func(*args, **kwargs)
            caching_service.set(cache_key, result, ttl)
            logger.debug(f"Cached analytics data: {func_name}")
            
            return result
        
        wrapper.cache_clear = lambda: caching_service.clear_pattern(f"analytics:{func.__name__}:*")
        
        return wrapper
    return decorator


# Global caching service instance
caching_service = CachingService()


# Cache management utilities

class CacheManager:
    """Utility class for cache management operations"""
    
    @staticmethod
    def warm_up_user_cache(user_id: str):
        """Pre-load commonly accessed user data into cache"""
        try:
            from app.services.advanced_analytics_service import advanced_analytics_service
            
            # Pre-load dashboard data
            dashboard_data = advanced_analytics_service.get_advanced_dashboard(user_id)
            if 'error' not in dashboard_data:
                cache_key = f"user:{user_id}:dashboard"
                caching_service.set(cache_key, dashboard_data, ttl=1800)  # 30 minutes
            
            # Pre-load shot analytics
            shot_analytics = advanced_analytics_service.get_shot_wise_analytics(user_id, 'all')
            if 'error' not in shot_analytics:
                cache_key = f"user:{user_id}:shot_analytics:all"
                caching_service.set(cache_key, shot_analytics, ttl=3600)  # 1 hour
            
            logger.info(f"Cache warmed up for user: {user_id}")
            
        except Exception as e:
            logger.error(f"Error warming up cache for user {user_id}: {e}")
    
    @staticmethod
    def invalidate_user_cache(user_id: str):
        """Invalidate all cache for a specific user"""
        try:
            deleted_count = caching_service.clear_pattern(f"user:{user_id}:*")
            logger.info(f"Invalidated {deleted_count} cache entries for user: {user_id}")
            
        except Exception as e:
            logger.error(f"Error invalidating cache for user {user_id}: {e}")
    
    @staticmethod
    def clear_analytics_cache():
        """Clear all analytics cache"""
        try:
            deleted_count = caching_service.clear_pattern("analytics:*")
            logger.info(f"Cleared {deleted_count} analytics cache entries")
            
        except Exception as e:
            logger.error(f"Error clearing analytics cache: {e}")
    
    @staticmethod
    def get_cache_health() -> Dict[str, Any]:
        """Get cache health status"""
        try:
            stats = caching_service.get_stats()
            
            # Determine health status
            if stats.get('hit_rate', 0) < 30:
                health_status = 'poor'
            elif stats.get('hit_rate', 0) < 60:
                health_status = 'fair'
            else:
                health_status = 'good'
            
            return {
                'status': health_status,
                'stats': stats,
                'recommendations': CacheManager._get_cache_recommendations(stats)
            }
            
        except Exception as e:
            logger.error(f"Error getting cache health: {e}")
            return {'status': 'error', 'error': str(e)}
    
    @staticmethod
    def _get_cache_recommendations(stats: Dict[str, Any]) -> list:
        """Get cache optimization recommendations"""
        recommendations = []
        
        hit_rate = stats.get('hit_rate', 0)
        if hit_rate < 50:
            recommendations.append("Consider increasing cache TTL for frequently accessed data")
        
        memory_size = stats.get('memory_cache_size', 0)
        if memory_size > 1000:
            recommendations.append("Memory cache size is large, consider cleanup")
        
        error_count = stats.get('errors', 0)
        if error_count > 10:
            recommendations.append("High error count detected, check cache service health")
        
        if not stats.get('redis_available'):
            recommendations.append("Redis not available, using memory cache only")
        
        return recommendations


# Global cache manager instance
cache_manager = CacheManager()