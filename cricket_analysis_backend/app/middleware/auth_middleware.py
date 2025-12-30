"""
Enhanced Authentication Middleware with Token Blacklisting
"""

import logging
from functools import wraps
from datetime import datetime
from flask import jsonify, request
from flask_jwt_extended import verify_jwt_in_request, get_jwt_identity, get_jwt
from app.models.user import User
from app.services.token_service import token_service

logger = logging.getLogger(__name__)

def jwt_required_with_user(optional=False, role=None, premium_required=False):
    """
    JWT authentication decorator with user loading and permission checking

    Args:
        optional: If True, authentication is optional
        role: Required user role
        premium_required: If True, requires premium subscription
    """
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            # Skip authentication for OPTIONS requests (CORS preflight)
            if request.method == 'OPTIONS':
                return f(*args, **kwargs)

            try:
                # Verify JWT token
                verify_jwt_in_request(optional=optional)
                
                # Get user identity from token
                user_identity = get_jwt_identity()
                
                if not user_identity and not optional:
                    return jsonify({
                        'success': False,
                        'error': 'Authentication required',
                        'message': 'Valid authentication token required'
                    }), 401
                
                # Check token blacklisting if we have a token
                if user_identity:
                    jwt_data = get_jwt()
                    jti = jwt_data.get('jti')
                    iat = jwt_data.get('iat')  # Issued at timestamp
                    
                    # Check if specific token is blacklisted
                    if jti and token_service.is_token_blacklisted(jti):
                        logger.warning(f"Blacklisted token used: {jti[:8]}... for user {user_identity}")
                        return jsonify({
                            'success': False,
                            'error': 'Token invalid',
                            'message': 'Your session has been terminated. Please log in again.'
                        }), 401
                    
                    # Check if all user tokens are blacklisted
                    if iat:
                        token_issued_at = datetime.fromtimestamp(iat)
                        if token_service.is_user_tokens_blacklisted(user_identity, token_issued_at):
                            logger.warning(f"User-level blacklisted token used for user {user_identity}")
                            return jsonify({
                                'success': False,
                                'error': 'Token invalid',
                                'message': 'Your session has expired. Please log in again.'
                            }), 401
                
                current_user = None
                if user_identity:
                    # Load user from database
                    current_user = User.objects(id=user_identity).first()
                    
                    if not current_user:
                        return jsonify({
                            'success': False,
                            'error': 'User not found',
                            'message': 'User associated with token not found'
                        }), 401
                    
                    # Check if user is active
                    if not current_user.is_active:
                        return jsonify({
                            'success': False,
                            'error': 'Account inactive',
                            'message': 'User account has been deactivated'
                        }), 401
                    
                    # Update last activity
                    current_user.update_last_activity()
                    
                    # Check role requirement
                    if role and current_user.role != role:
                        return jsonify({
                            'success': False,
                            'error': 'Insufficient permissions',
                            'message': f'Requires {role} role'
                        }), 403
                    
                    # Check premium requirement
                    if premium_required and not current_user.is_premium:
                        return jsonify({
                            'success': False,
                            'error': 'Premium required',
                            'message': 'This feature requires a premium subscription'
                        }), 403
                
                # Add current_user to kwargs
                kwargs['current_user'] = current_user
                
                return f(*args, **kwargs)
                
            except Exception as e:
                logger.error(f"Authentication error: {e}")
                return jsonify({
                    'success': False,
                    'error': 'Authentication failed',
                    'message': str(e)
                }), 401
        
        return decorated_function
    return decorator

def admin_required(f):
    """Decorator that requires admin role"""
    return jwt_required_with_user(role='admin')(f)

def coach_required(f):
    """Decorator that requires coach role"""
    return jwt_required_with_user(role='coach')(f)

def premium_required(f):
    """Decorator that requires premium subscription"""
    return jwt_required_with_user(premium_required=True)(f)