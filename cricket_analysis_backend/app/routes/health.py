"""
Health Check Routes
"""

import logging
from flask import Blueprint, jsonify
from mongoengine.connection import get_db

logger = logging.getLogger(__name__)

health_bp = Blueprint('health', __name__)

@health_bp.route('/health', methods=['GET'])
def health_check():
    """Comprehensive health check endpoint"""
    status = {
        'status': 'healthy',
        'components': {},
        'timestamp': None,
        'version': '1.0.0'
    }
    
    overall_healthy = True
    
    # Check database connection
    try:
        db = get_db()
        db.command('ping')
        status['components']['database'] = {
            'status': 'healthy',
            'details': 'MongoDB connection successful'
        }
    except Exception as e:
        status['components']['database'] = {
            'status': 'unhealthy',
            'details': f'MongoDB connection failed: {str(e)}'
        }
        overall_healthy = False
    
    # Check AI models
    try:
        from app.ai.model_loader import model_loader
        model_validation = model_loader.validate_models()
        model_status = 'healthy'
        model_issues = []
        
        for model_name, validation_result in model_validation.items():
            if not validation_result.startswith('OK'):
                model_status = 'degraded' if 'ERROR' not in validation_result else 'unhealthy'
                model_issues.append(f"{model_name}: {validation_result}")
        
        status['components']['ai_models'] = {
            'status': model_status,
            'details': model_validation,
            'issues': model_issues if model_issues else None
        }
        
        if model_status == 'unhealthy':
            overall_healthy = False
            
    except Exception as e:
        status['components']['ai_models'] = {
            'status': 'unhealthy',
            'details': f'Model validation failed: {str(e)}'
        }
        overall_healthy = False
    
    # Check file system
    try:
        import os
        upload_dir = 'uploads'
        models_dir = 'models'
        logs_dir = 'logs'
        
        fs_issues = []
        if not os.path.exists(upload_dir):
            fs_issues.append(f"Upload directory missing: {upload_dir}")
        if not os.path.exists(models_dir):
            fs_issues.append(f"Models directory missing: {models_dir}")
        if not os.path.exists(logs_dir):
            fs_issues.append(f"Logs directory missing: {logs_dir}")
        
        if fs_issues:
            status['components']['filesystem'] = {
                'status': 'degraded',
                'details': 'Some directories missing',
                'issues': fs_issues
            }
        else:
            status['components']['filesystem'] = {
                'status': 'healthy',
                'details': 'All required directories exist'
            }
            
    except Exception as e:
        status['components']['filesystem'] = {
            'status': 'unhealthy',
            'details': f'Filesystem check failed: {str(e)}'
        }
        overall_healthy = False
    
    # Set overall status
    status['status'] = 'healthy' if overall_healthy else 'unhealthy'
    
    # Add timestamp
    from datetime import datetime
    status['timestamp'] = datetime.utcnow().isoformat()
    
    http_status = 200 if overall_healthy else 503
    return jsonify(status), http_status

@health_bp.route('/health/ready', methods=['GET'])
def readiness_check():
    """Readiness check for Kubernetes"""
    try:
        # Check critical components only
        db = get_db()
        db.command('ping')
        
        # Check if AI models can be loaded
        from app.ai.model_loader import model_loader
        classifier = model_loader.load_shot_classifier()
        if classifier is None:
            raise Exception("Shot classifier not available")
        
        return jsonify({
            'status': 'ready',
            'timestamp': None
        }), 200
        
    except Exception as e:
        logger.error(f"Readiness check failed: {e}")
        return jsonify({
            'status': 'not_ready',
            'error': str(e),
            'timestamp': None
        }), 503

@health_bp.route('/health/live', methods=['GET'])
def liveness_check():
    """Liveness check for Kubernetes"""
    try:
        # Basic application liveness check
        return jsonify({
            'status': 'alive',
            'timestamp': None
        }), 200
        
    except Exception as e:
        logger.error(f"Liveness check failed: {e}")
        return jsonify({
            'status': 'dead',
            'error': str(e),
            'timestamp': None
        }), 503

@health_bp.route('/health/models', methods=['GET'])
def models_status():
    """Detailed model status endpoint"""
    try:
        from app.ai.model_loader import model_loader
        validation_results = model_loader.validate_models()
        available_models = model_loader.list_available_models()
        
        return jsonify({
            'validation': validation_results,
            'available': available_models,
            'timestamp': None
        }), 200
        
    except Exception as e:
        logger.error(f"Model status check failed: {e}")
        return jsonify({
            'error': str(e),
            'timestamp': None
        }), 500