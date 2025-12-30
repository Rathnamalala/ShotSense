"""
Secure Media Routes with Authorization and Caching
"""

import logging
from flask import Blueprint, request, jsonify, current_app, Response
from app.middleware.auth_middleware import jwt_required_with_user
from app.middleware.security_middleware import rate_limit_by_ip
from app.services.secure_image_service import secure_image_service

logger = logging.getLogger(__name__)

secure_media_bp = Blueprint('secure_media', __name__)


@secure_media_bp.route('/analysis/<analysis_id>/image', methods=['GET'])
@jwt_required_with_user()
# @rate_limit_by_ip(max_requests=100, window=3600)  # 100 image requests per hour  # DISABLED for development
def get_analysis_image(analysis_id, current_user):
    """
    Securely serve analysis images with proper authorization
    
    Query Parameters:
    - type: 'original', 'processed', 'thumbnail' (default: 'original')
    - size: 'small', 'medium', 'large' (for thumbnails, default: 'medium')
    """
    try:
        # Get query parameters
        image_type = request.args.get('type', 'original')
        thumbnail_size = request.args.get('size', 'medium')
        
        # Validate parameters
        valid_types = ['original', 'processed', 'thumbnail']
        valid_sizes = ['small', 'medium', 'large']
        
        if image_type not in valid_types:
            return jsonify({
                'success': False,
                'error': 'Invalid image type',
                'message': f'Image type must be one of: {", ".join(valid_types)}'
            }), 400
        
        if thumbnail_size not in valid_sizes:
            thumbnail_size = 'medium'
        
        # Serve image through secure service
        success, response, headers = secure_image_service.serve_analysis_image(
            analysis_id, 
            str(current_user.id), 
            image_type, 
            thumbnail_size
        )
        
        if success:
            # If response is a Flask Response object, add security headers
            if isinstance(response, Response):
                for header, value in headers.items():
                    response.headers[header] = value
                return response
            else:
                # If response is a send_file object, create response with headers
                resp = response
                for header, value in headers.items():
                    resp.headers[header] = value
                return resp
        else:
            return jsonify({
                'success': False,
                **response
            }), 404 if response.get('error') == 'Image not found' else 403
            
    except Exception as e:
        logger.error(f"Error serving analysis image: {e}")
        return jsonify({
            'success': False,
            'error': 'Image service error',
            'message': 'Unable to serve image'
        }), 500


@secure_media_bp.route('/users/<user_id>/profile-image', methods=['GET'])
@jwt_required_with_user()
# @rate_limit_by_ip(max_requests=50, window=3600)  # 50 profile image requests per hour  # DISABLED for development
def get_user_profile_image(user_id, current_user):
    """
    Securely serve user profile images with privacy controls
    
    Query Parameters:
    - size: 'small', 'medium', 'large' (default: 'medium')
    """
    try:
        # Get query parameters
        thumbnail_size = request.args.get('size', 'medium')
        
        valid_sizes = ['small', 'medium', 'large']
        if thumbnail_size not in valid_sizes:
            thumbnail_size = 'medium'
        
        # Serve image through secure service
        success, response, headers = secure_image_service.serve_profile_image(
            user_id, 
            str(current_user.id), 
            thumbnail_size
        )
        
        if success:
            # If response is a Flask Response object, add security headers
            if isinstance(response, Response):
                for header, value in headers.items():
                    response.headers[header] = value
                return response
            else:
                # If response is a send_file object, create response with headers
                resp = response
                for header, value in headers.items():
                    resp.headers[header] = value
                return resp
        else:
            return jsonify({
                'success': False,
                **response
            }), 404 if response.get('error') == 'Image not found' else 403
            
    except Exception as e:
        logger.error(f"Error serving profile image: {e}")
        return jsonify({
            'success': False,
            'error': 'Image service error',
            'message': 'Unable to serve profile image'
        }), 500


@secure_media_bp.route('/analysis/<analysis_id>/images/batch', methods=['GET'])
@jwt_required_with_user()
# @rate_limit_by_ip(max_requests=20, window=3600)  # 20 batch requests per hour  # DISABLED for development
def get_analysis_images_batch(analysis_id, current_user):
    """
    Get multiple image variants of an analysis in a single request
    
    Returns URLs for different image types and sizes
    """
    try:
        from app.models.analysis import Analysis
        
        # Check if user can access this analysis
        analysis = Analysis.objects(id=analysis_id).first()
        if not analysis:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': 'Analysis does not exist'
            }), 404
        
        # Check ownership or sharing permissions
        if str(analysis.user.id) != str(current_user.id) and current_user.role != 'admin':
            # Check sharing permissions here if implemented
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You do not have permission to access this analysis'
            }), 403
        
        # Generate URLs for different image variants
        base_url = f"/api/secure-media/analysis/{analysis_id}/image"
        
        image_urls = {
            'original': f"{base_url}?type=original",
            'processed': f"{base_url}?type=processed",
            'thumbnails': {
                'small': f"{base_url}?type=thumbnail&size=small",
                'medium': f"{base_url}?type=thumbnail&size=medium",
                'large': f"{base_url}?type=thumbnail&size=large"
            }
        }
        
        return jsonify({
            'success': True,
            'analysis_id': analysis_id,
            'image_urls': image_urls,
            'file_type': analysis.file_type,
            'created_at': analysis.created_at.isoformat() if analysis.created_at else None
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting batch analysis images: {e}")
        return jsonify({
            'success': False,
            'error': 'Batch image service error',
            'message': 'Unable to get analysis images'
        }), 500


@secure_media_bp.route('/image/optimize', methods=['POST'])
@jwt_required_with_user(role='admin')  # Only admins can optimize images
# @rate_limit_by_ip(max_requests=10, window=3600)  # 10 optimization requests per hour  # DISABLED for development
def optimize_image():
    """
    Optimize an image for better performance and storage
    
    Body:
    - file_path: Path to image file
    - max_width: Maximum width (optional)
    - max_height: Maximum height (optional)  
    - quality: JPEG quality 1-100 (optional)
    """
    try:
        data = request.get_json()
        
        if not data or not data.get('file_path'):
            return jsonify({
                'success': False,
                'error': 'Missing file path',
                'message': 'File path is required'
            }), 400
        
        file_path = data['file_path']
        max_width = data.get('max_width', 1920)
        max_height = data.get('max_height', 1080)
        quality = data.get('quality', 85)
        
        # Validate parameters
        if not isinstance(max_width, int) or max_width < 100 or max_width > 4000:
            max_width = 1920
        
        if not isinstance(max_height, int) or max_height < 100 or max_height > 4000:
            max_height = 1080
        
        if not isinstance(quality, int) or quality < 1 or quality > 100:
            quality = 85
        
        # Optimize image
        optimized_path = secure_image_service.optimize_image(
            file_path, max_width, max_height, quality
        )
        
        return jsonify({
            'success': True,
            'original_path': file_path,
            'optimized_path': optimized_path,
            'message': 'Image optimized successfully'
        }), 200
        
    except Exception as e:
        logger.error(f"Error optimizing image: {e}")
        return jsonify({
            'success': False,
            'error': 'Image optimization error',
            'message': 'Unable to optimize image'
        }), 500


@secure_media_bp.route('/cache/stats', methods=['GET'])
@jwt_required_with_user(role='admin')  # Only admins can view cache stats
def get_cache_stats():
    """Get image cache statistics"""
    try:
        import os
        
        cache_dir = os.path.join(current_app.config.get('UPLOAD_FOLDER', 'uploads'), 'thumbnails')
        
        stats = {
            'cache_enabled': True,
            'cache_directory': cache_dir,
            'thumbnail_sizes': list(secure_image_service.thumbnail_sizes.keys()),
            'cache_duration_hours': secure_image_service.cache_duration.total_seconds() / 3600
        }
        
        # Count cached files if directory exists
        if os.path.exists(cache_dir):
            total_files = 0
            total_size = 0
            
            for size_dir in os.listdir(cache_dir):
                size_path = os.path.join(cache_dir, size_dir)
                if os.path.isdir(size_path):
                    size_files = len(os.listdir(size_path))
                    size_bytes = sum(
                        os.path.getsize(os.path.join(size_path, f)) 
                        for f in os.listdir(size_path)
                        if os.path.isfile(os.path.join(size_path, f))
                    )
                    
                    stats[f'{size_dir}_cached_files'] = size_files
                    stats[f'{size_dir}_cache_size_mb'] = round(size_bytes / (1024 * 1024), 2)
                    
                    total_files += size_files
                    total_size += size_bytes
            
            stats['total_cached_files'] = total_files
            stats['total_cache_size_mb'] = round(total_size / (1024 * 1024), 2)
        else:
            stats['cache_status'] = 'Cache directory not created yet'
        
        return jsonify({
            'success': True,
            'cache_stats': stats
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting cache stats: {e}")
        return jsonify({
            'success': False,
            'error': 'Cache stats error',
            'message': 'Unable to retrieve cache statistics'
        }), 500


@secure_media_bp.route('/cache/clear', methods=['POST'])
@jwt_required_with_user(role='admin')  # Only admins can clear cache
def clear_image_cache():
    """Clear image thumbnail cache"""
    try:
        import shutil
        
        cache_dir = os.path.join(current_app.config.get('UPLOAD_FOLDER', 'uploads'), 'thumbnails')
        
        if os.path.exists(cache_dir):
            shutil.rmtree(cache_dir)
            os.makedirs(cache_dir, exist_ok=True)
            
            return jsonify({
                'success': True,
                'message': 'Image cache cleared successfully'
            }), 200
        else:
            return jsonify({
                'success': True,
                'message': 'Cache directory did not exist'
            }), 200
            
    except Exception as e:
        logger.error(f"Error clearing cache: {e}")
        return jsonify({
            'success': False,
            'error': 'Cache clear error',
            'message': 'Unable to clear cache'
        }), 500