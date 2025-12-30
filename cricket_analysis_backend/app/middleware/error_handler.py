"""
Global Error Handlers
"""

import logging
from flask import jsonify, request
from werkzeug.exceptions import HTTPException
from mongoengine.errors import ValidationError, DoesNotExist
from jwt.exceptions import InvalidTokenError

logger = logging.getLogger(__name__)

def setup_error_handlers(app):
    """Setup global error handlers for the application"""
    
    @app.errorhandler(400)
    def handle_bad_request(error):
        logger.warning(f"Bad request: {request.url} - {error}")
        return jsonify({
            'success': False,
            'error': 'Bad request',
            'message': str(error.description) if hasattr(error, 'description') else 'Invalid request'
        }), 400
    
    @app.errorhandler(401)
    def handle_unauthorized(error):
        logger.warning(f"Unauthorized access: {request.url}")
        return jsonify({
            'success': False,
            'error': 'Unauthorized',
            'message': 'Authentication required'
        }), 401
    
    @app.errorhandler(403)
    def handle_forbidden(error):
        logger.warning(f"Forbidden access: {request.url}")
        return jsonify({
            'success': False,
            'error': 'Forbidden',
            'message': 'Insufficient permissions'
        }), 403
    
    @app.errorhandler(404)
    def handle_not_found(error):
        return jsonify({
            'success': False,
            'error': 'Not found',
            'message': 'The requested resource was not found'
        }), 404
    
    @app.errorhandler(405)
    def handle_method_not_allowed(error):
        return jsonify({
            'success': False,
            'error': 'Method not allowed',
            'message': f'Method {request.method} not allowed for this endpoint'
        }), 405
    
    @app.errorhandler(413)
    def handle_payload_too_large(error):
        return jsonify({
            'success': False,
            'error': 'Payload too large',
            'message': 'File size exceeds maximum allowed limit'
        }), 413
    
    @app.errorhandler(422)
    def handle_unprocessable_entity(error):
        return jsonify({
            'success': False,
            'error': 'Unprocessable entity',
            'message': 'Request data validation failed'
        }), 422
    
    @app.errorhandler(429)
    def handle_too_many_requests(error):
        return jsonify({
            'success': False,
            'error': 'Too many requests',
            'message': 'Rate limit exceeded. Please try again later'
        }), 429
    
    @app.errorhandler(500)
    def handle_internal_server_error(error):
        logger.error(f"Internal server error: {request.url} - {error}")
        return jsonify({
            'success': False,
            'error': 'Internal server error',
            'message': 'An unexpected error occurred'
        }), 500
    
    @app.errorhandler(ValidationError)
    def handle_validation_error(error):
        logger.warning(f"Validation error: {error}")
        return jsonify({
            'success': False,
            'error': 'Validation error',
            'message': str(error)
        }), 400
    
    @app.errorhandler(DoesNotExist)
    def handle_does_not_exist(error):
        return jsonify({
            'success': False,
            'error': 'Resource not found',
            'message': 'The requested resource does not exist'
        }), 404
    
    @app.errorhandler(InvalidTokenError)
    def handle_invalid_token(error):
        return jsonify({
            'success': False,
            'error': 'Invalid token',
            'message': 'Authentication token is invalid or expired'
        }), 401
    
    @app.errorhandler(Exception)
    def handle_generic_exception(error):
        logger.error(f"Unhandled exception: {request.url} - {error}", exc_info=True)
        
        # Don't expose internal errors in production
        if app.config.get('DEBUG'):
            message = str(error)
        else:
            message = 'An unexpected error occurred'
        
        return jsonify({
            'success': False,
            'error': 'Internal server error',
            'message': message
        }), 500