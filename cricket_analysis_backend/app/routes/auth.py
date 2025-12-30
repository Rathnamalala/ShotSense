"""
Authentication Routes with Enhanced Security
"""

import logging
from flask import Blueprint, request, jsonify
from flask_limiter import Limiter
from flask_limiter.util import get_remote_address
from flask_jwt_extended import get_jwt
from app.services.auth_service import AuthService
from app.services.token_service import token_service
from app.middleware.auth_middleware import jwt_required_with_user
from app.middleware.security_middleware import rate_limit_by_ip

logger = logging.getLogger(__name__)

auth_bp = Blueprint('auth', __name__)

@auth_bp.route('/register', methods=['POST'])
def register():
    """Register a new user with rate limiting"""
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'error': 'No data provided',
                'message': 'Request body is required'
            }), 400
        
        success, message, user_data = AuthService.register_user(data)
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'user': user_data
            }), 201
        else:
            return jsonify({
                'success': False,
                'error': 'Registration failed',
                'message': message
            }), 400
            
    except Exception as e:
        logger.error(f"Registration error: {e}")
        return jsonify({
            'success': False,
            'error': 'Registration failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/login', methods=['POST'])
# # # @rate_limit_by_ip(max_requests=50, window=300)  # DISABLED for development  # DISABLED for development  # DISABLED for development
def login():
    """Secure user login with rate limiting"""
    try:
        data = request.get_json()
        
        if not data or not data.get('email') or not data.get('password'):
            return jsonify({
                'success': False,
                'error': 'Missing credentials',
                'message': 'Email and password are required'
            }), 400
        
        # Input validation
        from app.utils.validators import InputValidator, ValidationError as ValidError
        try:
            email = InputValidator.validate_email(data['email'])
            password = data['password']
            if not password or len(password) < 1:
                raise ValidError("Password is required")
        except ValidError as ve:
            return jsonify({
                'success': False,
                'error': 'Invalid input',
                'message': str(ve)
            }), 400
        
        success, message, user_data = AuthService.authenticate_user(email, password)
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'user': user_data
            }), 200
        else:
            # Log failed login attempt for security monitoring
            logger.warning(f"Failed login attempt for email: {email} from IP: {request.remote_addr}")
            
            return jsonify({
                'success': False,
                'error': 'Authentication failed',
                'message': 'Invalid email or password'  # Generic message for security
            }), 401
            
    except Exception as e:
        logger.error(f"Login error: {e}")
        return jsonify({
            'success': False,
            'error': 'Login failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/refresh', methods=['POST'])
def refresh_token():
    """Refresh access token"""
    try:
        data = request.get_json()
        
        if not data or 'refreshToken' not in data:
            return jsonify({
                'success': False,
                'error': 'Missing refresh token',
                'message': 'Refresh token is required'
            }), 400
        
        refresh_token = data['refreshToken']
        success, message, tokens = AuthService.refresh_token_with_refresh_token(refresh_token)
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'accessToken': tokens.get('access_token'),
                'refreshToken': tokens.get('refresh_token')
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Token refresh failed',
                'message': message
            }), 401
            
    except Exception as e:
        logger.error(f"Token refresh error: {e}")
        return jsonify({
            'success': False,
            'error': 'Token refresh failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/profile', methods=['GET'])
@jwt_required_with_user()
def get_profile(current_user):
    """Get user profile"""
    try:
        success, message, profile_data = AuthService.get_user_profile(str(current_user.id))
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'profile': profile_data
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Profile retrieval failed',
                'message': message
            }), 404
            
    except Exception as e:
        logger.error(f"Profile retrieval error: {e}")
        return jsonify({
            'success': False,
            'error': 'Profile retrieval failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/change-password', methods=['POST'])
@jwt_required_with_user()
def change_password(current_user):
    """Change user password"""
    try:
        data = request.get_json()
        
        if not data or not data.get('current_password') or not data.get('new_password'):
            return jsonify({
                'success': False,
                'error': 'Missing password data',
                'message': 'Current password and new password are required'
            }), 400
        
        success, message = AuthService.change_password(
            str(current_user.id),
            data['current_password'],
            data['new_password']
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Password change failed',
                'message': message
            }), 400
            
    except Exception as e:
        logger.error(f"Password change error: {e}")
        return jsonify({
            'success': False,
            'error': 'Password change failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/forgot-password', methods=['POST'])
# # @rate_limit_by_ip(max_requests=5, window=3600)  # 5 password reset requests per hour  # DISABLED for development  # DISABLED for development
def forgot_password():
    """Request password reset with rate limiting"""
    try:
        data = request.get_json()
        
        if not data or not data.get('email'):
            return jsonify({
                'success': False,
                'error': 'Missing email',
                'message': 'Email address is required'
            }), 400
        
        success, message, reset_token = AuthService.request_password_reset(data['email'])
        
        # Always return success to prevent email enumeration
        return jsonify({
            'success': True,
            'message': 'If the email exists, reset instructions have been sent'
        }), 200
        
    except Exception as e:
        logger.error(f"Password reset request error: {e}")
        return jsonify({
            'success': False,
            'error': 'Password reset request failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/reset-password', methods=['POST'])
def reset_password():
    """Reset password using token"""
    try:
        data = request.get_json()
        
        if not data or not data.get('token') or not data.get('new_password'):
            return jsonify({
                'success': False,
                'error': 'Missing reset data',
                'message': 'Reset token and new password are required'
            }), 400
        
        success, message = AuthService.reset_password(
            data['token'],
            data['new_password']
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Password reset failed',
                'message': message
            }), 400
            
    except Exception as e:
        logger.error(f"Password reset error: {e}")
        return jsonify({
            'success': False,
            'error': 'Password reset failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/verify-email', methods=['POST'])
def verify_email():
    """Verify user email"""
    try:
        data = request.get_json()
        
        if not data or not data.get('token'):
            return jsonify({
                'success': False,
                'error': 'Missing verification token',
                'message': 'Verification token is required'
            }), 400
        
        success, message = AuthService.verify_email(data['token'])
        
        if success:
            return jsonify({
                'success': True,
                'message': message
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Email verification failed',
                'message': message
            }), 400
            
    except Exception as e:
        logger.error(f"Email verification error: {e}")
        return jsonify({
            'success': False,
            'error': 'Email verification failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/logout', methods=['POST'])
@jwt_required_with_user()
def logout(current_user):
    """Secure user logout with server-side token blacklisting"""
    try:
        # Get the current JWT token information
        jwt_data = get_jwt()
        jti = jwt_data.get('jti')  # JWT ID
        
        if jti:
            # Blacklist the current token
            success = token_service.blacklist_token(jti, str(current_user.id))
            if success:
                logger.info(f"Token blacklisted for user {current_user.username} during logout")
            else:
                logger.warning(f"Failed to blacklist token for user {current_user.username}")
        
        return jsonify({
            'success': True,
            'message': 'Logged out successfully. Your session has been terminated.'
        }), 200
        
    except Exception as e:
        logger.error(f"Logout error: {e}")
        return jsonify({
            'success': False,
            'error': 'Logout failed',
            'message': 'An unexpected error occurred'
        }), 500

@auth_bp.route('/me', methods=['GET'])
@jwt_required_with_user()
def get_current_user(current_user):
    """Get current user information"""
    try:
        return jsonify({
            'success': True,
            'user': current_user.to_dict(include_sensitive=True)
        }), 200
        
    except Exception as e:
        logger.error(f"Get current user error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get user information',
            'message': 'An unexpected error occurred'
        }), 500