"""
User Routes
"""

import logging
from flask import Blueprint, request, jsonify
from app.services.auth_service import AuthService
from app.middleware.auth_middleware import jwt_required_with_user

logger = logging.getLogger(__name__)

user_bp = Blueprint('user', __name__)

@user_bp.route('/profile', methods=['GET'])
@jwt_required_with_user()
def get_profile(current_user):
    """Get user profile"""
    try:
        return jsonify({
            'success': True,
            'profile': current_user.to_dict(include_sensitive=True)
        }), 200
        
    except Exception as e:
        logger.error(f"Get profile error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get profile',
            'message': 'An unexpected error occurred'
        }), 500

@user_bp.route('/profile', methods=['PUT'])
@jwt_required_with_user()
def update_profile(current_user):
    """Update user profile"""
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'error': 'No data provided',
                'message': 'Request body is required'
            }), 400
        
        success, message, updated_profile = AuthService.update_user_profile(
            str(current_user.id),
            data
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'profile': updated_profile
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Profile update failed',
                'message': message
            }), 400
            
    except Exception as e:
        logger.error(f"Update profile error: {e}")
        return jsonify({
            'success': False,
            'error': 'Profile update failed',
            'message': 'An unexpected error occurred'
        }), 500

@user_bp.route('/stats', methods=['GET'])
@jwt_required_with_user()
def get_user_stats(current_user):
    """Get user statistics"""
    try:
        stats = AuthService.get_user_stats(str(current_user.id))
        
        return jsonify({
            'success': True,
            'stats': stats
        }), 200
        
    except Exception as e:
        logger.error(f"Get user stats error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get statistics',
            'message': 'An unexpected error occurred'
        }), 500