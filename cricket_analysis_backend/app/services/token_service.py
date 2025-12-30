"""
Enterprise Token Management Service with Blacklisting
"""

import logging
import time
import hashlib
from datetime import datetime, timedelta
from typing import Dict, Any, Optional, Set, List
from flask import current_app
import redis
import json

logger = logging.getLogger(__name__)


class TokenService:
    """Enterprise token management with blacklisting and security features"""
    
    def __init__(self):
        self.redis_client = None
        self.memory_blacklist = set()  # Fallback for development
        self._init_redis()
    
    def _init_redis(self):
        """Initialize Redis connection for token management"""
        try:
            # Check if we're in an app context
            if current_app:
                redis_url = current_app.config.get('REDIS_URL', 'redis://localhost:6379/2')
            else:
                redis_url = 'redis://localhost:6379/2'
            
            self.redis_client = redis.from_url(redis_url, decode_responses=True)
            self.redis_client.ping()
            logger.info("Redis connected for token service")
        except RuntimeError:
            # No app context available yet
            self.redis_client = None
        except Exception as e:
            logger.warning(f"Redis not available for token service, using memory: {e}")
            self.redis_client = None
    
    def ensure_redis_connection(self):
        """Ensure Redis connection is initialized if not already done"""
        if self.redis_client is None:
            self._init_redis()
    
    def blacklist_token(self, jti: str, user_id: str, expires_at: datetime = None) -> bool:
        """
        Blacklist a token to prevent further use
        
        Args:
            jti: JWT ID (unique identifier for the token)
            user_id: User ID who owns the token
            expires_at: When the token expires naturally
            
        Returns:
            True if successfully blacklisted
        """
        try:
            # Ensure Redis connection is available
            self.ensure_redis_connection()
            
            if not expires_at:
                # Default blacklist for 24 hours if no expiry provided
                expires_at = datetime.utcnow() + timedelta(hours=24)
            
            blacklist_data = {
                'user_id': user_id,
                'blacklisted_at': datetime.utcnow().isoformat(),
                'expires_at': expires_at.isoformat()
            }
            
            if self.redis_client:
                # Store in Redis with automatic expiry
                key = f"blacklisted_token:{jti}"
                ttl = int((expires_at - datetime.utcnow()).total_seconds())
                
                if ttl > 0:
                    self.redis_client.setex(key, ttl, json.dumps(blacklist_data))
                    logger.info(f"Token {jti[:8]}... blacklisted for user {user_id}")
                    return True
            else:
                # Fallback to memory (development only)
                self.memory_blacklist.add(jti)
                logger.info(f"Token {jti[:8]}... blacklisted in memory for user {user_id}")
                return True
                
        except Exception as e:
            logger.error(f"Failed to blacklist token: {e}")
            return False
    
    def is_token_blacklisted(self, jti: str) -> bool:
        """
        Check if a token is blacklisted
        
        Args:
            jti: JWT ID to check
            
        Returns:
            True if token is blacklisted
        """
        try:
            if self.redis_client:
                key = f"blacklisted_token:{jti}"
                return self.redis_client.exists(key) > 0
            else:
                return jti in self.memory_blacklist
                
        except Exception as e:
            logger.error(f"Error checking token blacklist status: {e}")
            return False  # Allow token on error (fail open for availability)
    
    def blacklist_all_user_tokens(self, user_id: str) -> bool:
        """
        Blacklist all tokens for a user (useful for account security)
        
        Args:
            user_id: User ID whose tokens should be blacklisted
            
        Returns:
            True if successful
        """
        try:
            if self.redis_client:
                # Set a user-level blacklist timestamp
                key = f"user_token_blacklist:{user_id}"
                timestamp = datetime.utcnow().isoformat()
                
                # Store for 7 days (longer than typical token lifetime)
                self.redis_client.setex(key, 7 * 24 * 3600, timestamp)
                
                logger.info(f"All tokens blacklisted for user {user_id}")
                return True
            else:
                # For memory fallback, we can't easily track all user tokens
                logger.warning("User-level token blacklisting not available in memory mode")
                return False
                
        except Exception as e:
            logger.error(f"Failed to blacklist user tokens: {e}")
            return False
    
    def is_user_tokens_blacklisted(self, user_id: str, token_issued_at: datetime) -> bool:
        """
        Check if all user tokens issued before a certain time are blacklisted
        
        Args:
            user_id: User ID to check
            token_issued_at: When the token was issued
            
        Returns:
            True if user's tokens are globally blacklisted
        """
        try:
            if self.redis_client:
                key = f"user_token_blacklist:{user_id}"
                blacklist_timestamp = self.redis_client.get(key)
                
                if blacklist_timestamp:
                    blacklist_time = datetime.fromisoformat(blacklist_timestamp)
                    return token_issued_at < blacklist_time
                    
            return False
            
        except Exception as e:
            logger.error(f"Error checking user token blacklist: {e}")
            return False
    
    def cleanup_expired_blacklist_entries(self) -> int:
        """
        Cleanup expired blacklist entries (maintenance function)
        
        Returns:
            Number of entries cleaned up
        """
        try:
            if not self.redis_client:
                # For memory, clean up periodically (this is basic)
                # In production, Redis TTL handles this automatically
                return 0
            
            # Redis handles TTL automatically, but we can get stats
            pattern = "blacklisted_token:*"
            keys = self.redis_client.keys(pattern)
            
            logger.info(f"Currently {len(keys)} blacklisted tokens in Redis")
            return len(keys)
            
        except Exception as e:
            logger.error(f"Error during blacklist cleanup: {e}")
            return 0
    
    def get_blacklist_stats(self) -> Dict[str, Any]:
        """
        Get statistics about blacklisted tokens
        
        Returns:
            Dictionary with blacklist statistics
        """
        try:
            stats = {
                'total_blacklisted_tokens': 0,
                'blacklisted_users': 0,
                'redis_available': self.redis_client is not None,
                'last_cleanup': None
            }
            
            if self.redis_client:
                # Count blacklisted tokens
                token_keys = self.redis_client.keys("blacklisted_token:*")
                stats['total_blacklisted_tokens'] = len(token_keys)
                
                # Count blacklisted users
                user_keys = self.redis_client.keys("user_token_blacklist:*")
                stats['blacklisted_users'] = len(user_keys)
            else:
                stats['total_blacklisted_tokens'] = len(self.memory_blacklist)
            
            return stats
            
        except Exception as e:
            logger.error(f"Error getting blacklist stats: {e}")
            return {'error': str(e)}
    
    def revoke_refresh_token(self, refresh_token_jti: str, user_id: str) -> bool:
        """
        Revoke a specific refresh token
        
        Args:
            refresh_token_jti: Refresh token JTI to revoke
            user_id: User ID who owns the token
            
        Returns:
            True if successfully revoked
        """
        # Refresh tokens typically have longer expiry
        expires_at = datetime.utcnow() + timedelta(days=30)
        return self.blacklist_token(refresh_token_jti, user_id, expires_at)
    
    def is_token_format_valid(self, jti: str) -> bool:
        """
        Validate token format (basic security check)
        
        Args:
            jti: JWT ID to validate
            
        Returns:
            True if format is valid
        """
        if not jti or not isinstance(jti, str):
            return False
        
        # JTI should be at least 8 characters and contain valid characters
        if len(jti) < 8 or not all(c.isalnum() or c in '-_' for c in jti):
            return False
        
        return True


# Global token service instance
token_service = TokenService()