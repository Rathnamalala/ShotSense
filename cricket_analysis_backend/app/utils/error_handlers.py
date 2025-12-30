"""
Secure Error Handlers - Industry-standard error handling without information disclosure
"""

import logging
import traceback
from typing import Dict, Any, Tuple
from flask import request, current_app, jsonify
from werkzeug.exceptions import HTTPException
from mongoengine.errors import ValidationError, NotUniqueError, DoesNotExist, OperationError
from jwt.exceptions import InvalidTokenError, ExpiredSignatureError, DecodeError
from app.utils.validators import ValidationError as CustomValidationError

logger = logging.getLogger(__name__)


class SecureErrorHandler:
    """Secure error handling that prevents information disclosure"""
    
    @staticmethod
    def handle_validation_error(e: ValidationError) -> Tuple[Dict[str, Any], int]:
        """Handle MongoDB validation errors securely"""
        logger.error(f"Validation error: {str(e)}")
        
        # Log the full error for debugging, but return sanitized message
        error_fields = []
        if hasattr(e, 'errors') and e.errors:
            for field, error in e.errors.items():
                error_fields.append(f"Invalid {field}")
        
        return {
            'success': False,
            'error': 'Validation failed',
            'message': 'The submitted data contains errors',
            'fields': error_fields if error_fields else ['Data validation failed']
        }, 400
    
    @staticmethod
    def handle_custom_validation_error(e: CustomValidationError) -> Tuple[Dict[str, Any], int]:
        """Handle custom validation errors"""
        logger.error(f"Custom validation error: {str(e)}")
        
        return {
            'success': False,
            'error': 'Validation failed',
            'message': str(e)  # Our custom validation errors are safe to show
        }, 400
    
    @staticmethod
    def handle_not_unique_error(e: NotUniqueError) -> Tuple[Dict[str, Any], int]:
        """Handle duplicate key errors securely"""
        logger.error(f"Duplicate key error: {str(e)}")
        
        # Don't reveal which field is duplicated for security
        return {
            'success': False,
            'error': 'Duplicate data',
            'message': 'This information already exists in the system'
        }, 409
    
    @staticmethod
    def handle_does_not_exist_error(e: DoesNotExist) -> Tuple[Dict[str, Any], int]:
        """Handle not found errors securely"""
        logger.error(f"Document not found: {str(e)}")
        
        return {
            'success': False,
            'error': 'Not found',
            'message': 'The requested resource was not found'
        }, 404
    
    @staticmethod
    def handle_operation_error(e: OperationError) -> Tuple[Dict[str, Any], int]:
        """Handle database operation errors securely"""
        logger.error(f"Database operation error: {str(e)}")
        
        return {
            'success': False,
            'error': 'Database error',
            'message': 'A database error occurred. Please try again later.'
        }, 500
    
    @staticmethod
    def handle_jwt_error(e: InvalidTokenError) -> Tuple[Dict[str, Any], int]:
        """Handle JWT token errors securely"""
        logger.error(f"JWT error: {str(e)}")
        
        if isinstance(e, ExpiredSignatureError):
            return {
                'success': False,
                'error': 'Token expired',
                'message': 'Your session has expired. Please log in again.'
            }, 401
        
        return {
            'success': False,
            'error': 'Invalid token',
            'message': 'Authentication required. Please log in.'
        }, 401
    
    @staticmethod
    def handle_permission_error(message: str = None) -> Tuple[Dict[str, Any], int]:
        """Handle permission/authorization errors"""
        logger.warning(f"Permission denied: {message or 'Access denied'}")
        
        return {
            'success': False,
            'error': 'Permission denied',
            'message': 'You do not have permission to access this resource'
        }, 403
    
    @staticmethod
    def handle_rate_limit_error() -> Tuple[Dict[str, Any], int]:
        """Handle rate limiting errors"""
        logger.warning(f"Rate limit exceeded from IP: {request.remote_addr}")
        
        return {
            'success': False,
            'error': 'Rate limit exceeded',
            'message': 'Too many requests. Please try again later.'
        }, 429
    
    @staticmethod
    def handle_file_error(error_type: str, message: str = None) -> Tuple[Dict[str, Any], int]:
        """Handle file-related errors securely"""
        logger.error(f"File error ({error_type}): {message}")
        
        error_messages = {
            'size': 'File size exceeds the maximum allowed limit',
            'type': 'File type is not supported',
            'security': 'File failed security validation',
            'upload': 'File upload failed. Please try again.',
            'processing': 'File processing failed. Please try again.',
            'not_found': 'File not found'
        }
        
        return {
            'success': False,
            'error': f'File {error_type} error',
            'message': error_messages.get(error_type, 'File operation failed')
        }, 400 if error_type != 'not_found' else 404
    
    @staticmethod
    def handle_generic_error(e: Exception, operation: str = "operation") -> Tuple[Dict[str, Any], int]:
        """Handle generic errors securely without revealing sensitive information"""
        # Generate unique error ID for tracking
        import uuid
        error_id = str(uuid.uuid4())[:8]
        
        # Log the full error with traceback for debugging
        logger.error(f"Error ID {error_id} - {operation} failed: {str(e)}")
        logger.error(f"Traceback: {traceback.format_exc()}")
        
        # Return sanitized error response
        return {
            'success': False,
            'error': 'Internal error',
            'message': f'An error occurred during {operation}. Please try again later.',
            'error_id': error_id if current_app.debug else None
        }, 500
    
    @staticmethod
    def handle_http_error(e: HTTPException) -> Tuple[Dict[str, Any], int]:
        """Handle HTTP errors"""
        logger.warning(f"HTTP error {e.code}: {e.description}")
        
        # Common HTTP error messages
        messages = {
            400: 'Bad request - invalid input provided',
            401: 'Authentication required',
            403: 'Access forbidden',
            404: 'Resource not found',
            405: 'Method not allowed',
            406: 'Not acceptable',
            409: 'Conflict with existing data',
            413: 'Request too large',
            415: 'Unsupported media type',
            422: 'Unable to process request',
            429: 'Too many requests',
            500: 'Internal server error',
            502: 'Bad gateway',
            503: 'Service unavailable',
            504: 'Gateway timeout'
        }
        
        return {
            'success': False,
            'error': f'HTTP {e.code}',
            'message': messages.get(e.code, e.description or 'An error occurred')
        }, e.code


def register_error_handlers(app):
    """Register all error handlers with Flask app"""
    
    @app.errorhandler(ValidationError)
    def handle_validation_error(e):
        response, status = SecureErrorHandler.handle_validation_error(e)
        return jsonify(response), status
    
    @app.errorhandler(CustomValidationError)
    def handle_custom_validation_error(e):
        response, status = SecureErrorHandler.handle_custom_validation_error(e)
        return jsonify(response), status
    
    @app.errorhandler(NotUniqueError)
    def handle_not_unique_error(e):
        response, status = SecureErrorHandler.handle_not_unique_error(e)
        return jsonify(response), status
    
    @app.errorhandler(DoesNotExist)
    def handle_does_not_exist_error(e):
        response, status = SecureErrorHandler.handle_does_not_exist_error(e)
        return jsonify(response), status
    
    @app.errorhandler(OperationError)
    def handle_operation_error(e):
        response, status = SecureErrorHandler.handle_operation_error(e)
        return jsonify(response), status
    
    @app.errorhandler(InvalidTokenError)
    @app.errorhandler(ExpiredSignatureError)
    @app.errorhandler(DecodeError)
    def handle_jwt_error(e):
        response, status = SecureErrorHandler.handle_jwt_error(e)
        return jsonify(response), status
    
    @app.errorhandler(HTTPException)
    def handle_http_error(e):
        response, status = SecureErrorHandler.handle_http_error(e)
        return jsonify(response), status
    
    @app.errorhandler(Exception)
    def handle_generic_error(e):
        # Only handle if not already handled by other handlers
        if not isinstance(e, (HTTPException, ValidationError, NotUniqueError, 
                             DoesNotExist, OperationError, InvalidTokenError,
                             CustomValidationError)):
            response, status = SecureErrorHandler.handle_generic_error(e)
            return jsonify(response), status
        raise e