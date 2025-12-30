"""
Analysis Routes
"""

import logging
import os
from flask import Blueprint, request, jsonify, send_file, url_for, current_app
from werkzeug.utils import secure_filename
from app.services.analysis_service import AnalysisService
from app.services.storage_service import StorageService

from app.middleware.auth_middleware import jwt_required_with_user
import secrets
import datetime

logger = logging.getLogger(__name__)

analysis_bp = Blueprint('analysis', __name__)

def get_analysis_service():
    """Get analysis service instance"""
    return AnalysisService()

def get_storage_service():
    """Get storage service instance"""
    return StorageService()



@analysis_bp.route('/upload', methods=['POST'])
@jwt_required_with_user()
def upload_and_analyze(current_user):
    """Upload file and start analysis"""
    try:
        # Check if file is present
        if 'file' not in request.files:
            return jsonify({
                'success': False,
                'error': 'No file provided',
                'message': 'Please select a file to upload'
            }), 400
        
        file = request.files['file']
        
        if file.filename == '':
            return jsonify({
                'success': False,
                'error': 'No file selected',
                'message': 'Please select a file to upload'
            }), 400
        
        # Get metadata from form
        metadata = {
            'title': request.form.get('title', ''),
            'description': request.form.get('description', '')
        }
        
        # Upload file
        upload_success, upload_message, file_info = get_storage_service().upload_file(
            file, 
            str(current_user.id), 
            'analysis'
        )
        
        if not upload_success:
            return jsonify({
                'success': False,
                'error': 'File upload failed',
                'message': upload_message
            }), 400
        
        # Create analysis record
        analysis_success, analysis_message, analysis_id = get_analysis_service().create_analysis(
            str(current_user.id),
            file_info,
            metadata
        )
        
        if not analysis_success:
            # Clean up uploaded file
            get_storage_service().delete_file(file_info['file_path'])
            return jsonify({
                'success': False,
                'error': 'Analysis creation failed',
                'message': analysis_message
            }), 500
        
        # Start processing (in production, this would be async)
        process_success, process_message, analysis_results = get_analysis_service().process_analysis(analysis_id)
        
        if process_success:
            return jsonify({
                'success': True,
                'message': 'File uploaded and analysis completed successfully',
                'analysis_id': analysis_id,
                'analysis': analysis_results
            }), 201
        else:
            return jsonify({
                'success': True,
                'message': 'File uploaded successfully, analysis in progress',
                'analysis_id': analysis_id,
                'status': 'processing'
            }), 202
            
    except Exception as e:
        logger.error(f"Upload and analyze error: {e}")
        return jsonify({
            'success': False,
            'error': 'Upload failed',
            'message': 'An unexpected error occurred during upload'
        }), 500

@analysis_bp.route('/<analysis_id>', methods=['GET'])
@jwt_required_with_user()
def get_analysis(analysis_id, current_user):
    """Get analysis by ID"""
    try:
        success, message, analysis_data = get_analysis_service().get_analysis(
            analysis_id, 
            str(current_user.id)
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'analysis': analysis_data
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': message
            }), 404
            
    except Exception as e:
        logger.error(f"Get analysis error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to retrieve analysis',
            'message': 'An unexpected error occurred'
        }), 500

@analysis_bp.route('/user/<user_id>', methods=['GET'])
@jwt_required_with_user()
def get_user_analyses(user_id, current_user):
    """Get analyses for a user"""
    try:
        # Users can only access their own analyses unless they are admin
        if str(current_user.id) != user_id and current_user.role != 'admin':
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You can only access your own analyses'
            }), 403
        
        # Get query parameters
        limit = min(int(request.args.get('limit', 20)), 100)  # Max 100
        skip = int(request.args.get('skip', 0))
        status_filter = request.args.get('status')
        
        success, message, analyses = get_analysis_service().get_user_analyses(
            user_id, 
            limit, 
            skip, 
            status_filter
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'analyses': analyses,
                'pagination': {
                    'limit': limit,
                    'skip': skip,
                    'count': len(analyses)
                }
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Failed to retrieve analyses',
                'message': message
            }), 404
            
    except Exception as e:
        logger.error(f"Get user analyses error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to retrieve analyses',
            'message': 'An unexpected error occurred'
        }), 500

@analysis_bp.route('/<analysis_id>', methods=['PUT'])
@jwt_required_with_user()
def update_analysis(analysis_id, current_user):
    """Update analysis metadata"""
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'error': 'No data provided',
                'message': 'Request body is required'
            }), 400
        
        success, message, updated_analysis = get_analysis_service().update_analysis(
            analysis_id,
            str(current_user.id),
            data
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message,
                'analysis': updated_analysis
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Update failed',
                'message': message
            }), 404
            
    except Exception as e:
        logger.error(f"Update analysis error: {e}")
        return jsonify({
            'success': False,
            'error': 'Update failed',
            'message': 'An unexpected error occurred'
        }), 500

@analysis_bp.route('/<analysis_id>', methods=['DELETE'])
@jwt_required_with_user()
def delete_analysis(analysis_id, current_user):
    """Delete analysis"""
    try:
        success, message = get_analysis_service().delete_analysis(
            analysis_id,
            str(current_user.id)
        )
        
        if success:
            return jsonify({
                'success': True,
                'message': message
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Delete failed',
                'message': message
            }), 404
            
    except Exception as e:
        logger.error(f"Delete analysis error: {e}")
        return jsonify({
            'success': False,
            'error': 'Delete failed',
            'message': 'An unexpected error occurred'
        }), 500

@analysis_bp.route('/<analysis_id>/reprocess', methods=['POST'])
@jwt_required_with_user()
def reprocess_analysis(analysis_id, current_user):
    """Reprocess a failed analysis"""
    try:
        success, message = get_analysis_service().reprocess_analysis(analysis_id)
        
        if success:
            return jsonify({
                'success': True,
                'message': message
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'Reprocess failed',
                'message': message
            }), 400
            
    except Exception as e:
        logger.error(f"Reprocess analysis error: {e}")
        return jsonify({
            'success': False,
            'error': 'Reprocess failed',
            'message': 'An unexpected error occurred'
        }), 500

@analysis_bp.route('/statistics', methods=['GET'])
@jwt_required_with_user(role='admin')
def get_analysis_statistics(current_user):
    """Get global analysis statistics (admin only)"""
    try:
        stats = get_analysis_service().get_analysis_statistics()
        
        return jsonify({
            'success': True,
            'statistics': stats
        }), 200
        
    except Exception as e:
        logger.error(f"Get analysis statistics error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to retrieve statistics',
            'message': 'An unexpected error occurred'
        }), 500

@analysis_bp.route('/<analysis_id>/image', methods=['GET'])
@jwt_required_with_user()
def serve_analysis_image(analysis_id, current_user):
    """
    Serve analysis image file securely
    
    Args:
        analysis_id: ID of the analysis
        current_user: Authenticated user
        
    Returns:
        Image file or error response
    """
    # Extract user ID for authorized access
    user_id = str(current_user.id) if current_user else None
    return _serve_analysis_image_helper(analysis_id, user_id)

@analysis_bp.route('/<analysis_id>/public/image', methods=['GET'])
def serve_analysis_image_public(analysis_id):
    """
    Public endpoint to serve analysis image file without authentication (for testing)
    
    Args:
        analysis_id: ID of the analysis
        
    Returns:
        Image file or error response
    """
    # Pass None for user_id to bypass authorization checks
    return _serve_analysis_image_helper(analysis_id, user_id=None)
    
def _serve_analysis_image_helper(analysis_id, user_id=None):
    """
    Helper function to serve analysis image file
    
    Args:
        analysis_id: ID of the analysis
        user_id: Optional user ID for validation
        
    Returns:
        Image file or error response
    """
    try:
        # Get analysis with optional ownership validation
        success, message, analysis_data = get_analysis_service().get_analysis(
            analysis_id, 
            user_id  # Can be None for public access
        )
        
        if not success:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': 'Analysis not found or access denied'
            }), 404
        
        # Check if analysis has a file path
        file_path = analysis_data.get('file_path')
        if not file_path:
            return jsonify({
                'success': False,
                'error': 'No image file',
                'message': 'No image file associated with this analysis'
            }), 404
        
        # Normalize file path for cross-platform compatibility
        file_path = file_path.replace('\\', os.sep)
        
        # Ensure absolute file path
        if not os.path.isabs(file_path):
            file_path = os.path.join(current_app.root_path, '..', file_path)
            file_path = os.path.abspath(file_path)  # Normalize path
        
        # Debug log for path resolution
        logger.debug(f"Absolute file path: {file_path}")
        
        # Check if file exists on disk
        if not os.path.exists(file_path):
            logger.error(f"File not found on disk: {file_path}")
            # Try alternative paths as a fallback
            alt_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', file_path)
            alt_path = os.path.normpath(alt_path)
            logger.debug(f"Trying alternative path: {alt_path}")
            
            if os.path.exists(alt_path):
                file_path = alt_path
                logger.debug(f"Using alternative path: {alt_path}")
            else:
                return jsonify({
                    'success': False,
                    'error': 'File not found',
                    'message': 'Image file not found on server'
                }), 404
        
        # Check if it's an image file (additional security)
        file_type = analysis_data.get('file_type')
        if file_type != 'image':
            return jsonify({
                'success': False,
                'error': 'Invalid file type',
                'message': 'Requested file is not an image'
            }), 400
        
        # Get query parameter for thumbnail version if available
        thumbnail = request.args.get('thumb', 'false').lower() == 'true'
        if thumbnail:
            # Check if thumbnail exists (they have _thumb suffix)
            thumb_path = file_path.rsplit('.', 1)
            if len(thumb_path) == 2:
                thumb_path = f"{thumb_path[0]}_thumb.{thumb_path[1]}"
                if os.path.exists(thumb_path):
                    file_path = thumb_path
                    logger.debug(f"Using thumbnail: {thumb_path}")
        
        # Determine MIME type based on file extension
        file_extension = file_path.lower().split('.')[-1]
        mime_type_map = {
            'jpg': 'image/jpeg',
            'jpeg': 'image/jpeg',
            'png': 'image/png',
            'gif': 'image/gif',
            'bmp': 'image/bmp',
            'webp': 'image/webp'
        }
        mime_type = mime_type_map.get(file_extension, 'application/octet-stream')
        
        try:
            logger.debug(f"Attempting to serve file: {file_path} with mimetype: {mime_type}")
            response = send_file(
                file_path,
                mimetype=mime_type,
                as_attachment=False,
                download_name=analysis_data.get('original_filename', 'image.jpg')
            )
            logger.debug("File successfully prepared for sending")
            return response
        except FileNotFoundError as e:
            logger.error(f"File not found error when serving: {file_path}, Error: {str(e)}")
            return jsonify({
                'success': False,
                'error': 'File not found',
                'message': 'Image file could not be located on server',
                'path': file_path
            }), 404
        except PermissionError as e:
            logger.error(f"Permission error when serving: {file_path}, Error: {str(e)}")
            return jsonify({
                'success': False,
                'error': 'Permission denied',
                'message': 'Server does not have permission to access this file',
                'path': file_path
            }), 403
            
    except Exception as e:
        logger.error(f"Serve analysis image error: {str(e)}")
        # Get the traceback for debugging
        import traceback
        logger.error(f"Traceback: {traceback.format_exc()}")
        return jsonify({
            'success': False,
            'error': 'File serving failed',
            'message': 'An unexpected error occurred while serving the file',
            'details': str(e)
        }), 500

@analysis_bp.route('/batch', methods=['POST'])
@jwt_required_with_user(premium_required=True)
def batch_upload(current_user):
    """Batch upload multiple files (premium feature)"""
    try:
        files = request.files.getlist('files')
        
        if not files or len(files) == 0:
            return jsonify({
                'success': False,
                'error': 'No files provided',
                'message': 'Please select files to upload'
            }), 400
        
        if len(files) > 10:  # Limit batch size
            return jsonify({
                'success': False,
                'error': 'Too many files',
                'message': 'Maximum 10 files allowed per batch'
            }), 400
        
        results = []
        
        for file in files:
            if file.filename == '':
                continue
            
            try:
                # Upload file
                upload_success, upload_message, file_info = get_storage_service().upload_file(
                    file, 
                    str(current_user.id), 
                    'analysis'
                )
                
                if upload_success:
                    # Create analysis
                    analysis_success, analysis_message, analysis_id = get_analysis_service().create_analysis(
                        str(current_user.id),
                        file_info,
                        {'title': f"Batch analysis - {file.filename}"}
                    )
                    
                    if analysis_success:
                        results.append({
                            'filename': file.filename,
                            'success': True,
                            'analysis_id': analysis_id,
                            'status': 'uploaded'
                        })
                    else:
                        get_storage_service().delete_file(file_info['file_path'])
                        results.append({
                            'filename': file.filename,
                            'success': False,
                            'error': analysis_message
                        })
                else:
                    results.append({
                        'filename': file.filename,
                        'success': False,
                        'error': upload_message
                    })
                    
            except Exception as e:
                logger.error(f"Error processing file {file.filename}: {e}")
                results.append({
                    'filename': file.filename,
                    'success': False,
                    'error': str(e)
                })
        
        successful_uploads = len([r for r in results if r['success']])
        
        return jsonify({
            'success': True,
            'message': f'Batch upload completed. {successful_uploads}/{len(results)} files processed successfully',
            'results': results
        }), 200
        
    except Exception as e:
        logger.error(f"Batch upload error: {e}")
        return jsonify({
            'success': False,
            'error': 'Batch upload failed',
            'message': 'An unexpected error occurred'
        }), 500
        
# Sharing functionality

@analysis_bp.route('/<analysis_id>/share', methods=['POST'])
@jwt_required_with_user()
def create_shareable_link(current_user, analysis_id):
    """Create a shareable link for an analysis"""
    try:
        analysis_service = get_analysis_service()
        
        # Parse settings from request
        data = request.get_json() or {}
        is_public = data.get('isPublic', False)
        expiration_days = data.get('expirationDays', 30)
        allow_download = data.get('allowDownload', True)
        allow_feedback = data.get('allowFeedback', False)
        password = data.get('password')
        
        # Check if user owns this analysis or has admin rights
        if not analysis_service.can_user_access_analysis(analysis_id, current_user.id, require_owner=True):
            return jsonify({
                'success': False, 
                'error': 'Permission denied',
                'message': 'You do not have permission to share this analysis'
            }), 403
        
        # Generate a secure share token
        share_token = secrets.token_urlsafe(16)
        
        # Calculate expiration date
        expires_at = datetime.datetime.now() + datetime.timedelta(days=expiration_days) if expiration_days else None
        
        # Store sharing settings
        share_id = analysis_service.save_share_settings(
            analysis_id=analysis_id,
            user_id=current_user.id,
            share_token=share_token,
            is_public=is_public,
            expires_at=expires_at,
            allow_download=allow_download,
            allow_feedback=allow_feedback,
            password=password
        )
        
        # Create shareable URL
        share_url = url_for('analysis.get_shared_analysis', share_token=share_token, _external=True)
        
        return jsonify({
            'success': True,
            'data': {
                'shareUrl': share_url,
                'shareToken': share_token,
                'isPublic': is_public,
                'expiresAt': expires_at.isoformat() if expires_at else None
            }
        }), 200
        
    except Exception as e:
        logger.exception(f"Error creating shareable link: {str(e)}")
        return jsonify({
            'success': False,
            'error': 'Failed to create shareable link',
            'message': str(e)
        }), 500

@analysis_bp.route('/shared/<share_token>', methods=['GET'])
def get_shared_analysis(share_token):
    """Get a shared analysis using a share token"""
    try:
        analysis_service = get_analysis_service()
        
        # Check if share token is valid and not expired
        share_info = analysis_service.get_share_info(share_token)
        if not share_info:
            return jsonify({
                'success': False,
                'error': 'Invalid share link',
                'message': 'This share link is invalid or has expired'
            }), 404
        
        # Check if password is required
        if share_info.get('password'):
            # For passworded shares, we should handle auth
            password = request.args.get('password')
            if not password or password != share_info['password']:
                return jsonify({
                    'success': False,
                    'error': 'Authentication required',
                    'message': 'This shared analysis requires a password',
                    'requiresPassword': True
                }), 401
        
        # Increment view count
        analysis_service.increment_share_view_count(share_token)
        
        # Get analysis data
        analysis_id = share_info['analysis_id']
        analysis_data = analysis_service.get_analysis(analysis_id)
        
        # Check if analysis was found
        if not analysis_data:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': 'The shared analysis could not be found'
            }), 404
        
        # Return analysis data
        return jsonify({
            'success': True,
            'data': analysis_data,
            'shareInfo': {
                'isPublic': share_info['is_public'],
                'allowDownload': share_info['allow_download'],
                'allowFeedback': share_info['allow_feedback'],
                'expiresAt': share_info['expires_at'].isoformat() if share_info.get('expires_at') else None,
                'viewCount': share_info.get('view_count', 0)
            }
        }), 200
        
    except Exception as e:
        logger.exception(f"Error getting shared analysis: {str(e)}")
        return jsonify({
            'success': False,
            'error': 'Failed to get shared analysis',
            'message': str(e)
        }), 500

@analysis_bp.route('/<analysis_id>/share/email', methods=['POST'])
@jwt_required_with_user()
def share_via_email(current_user, analysis_id):
    """Share analysis via email"""
    try:
        analysis_service = get_analysis_service()
        
        # Parse request data
        data = request.get_json() or {}
        email = data.get('email')
        message = data.get('message', 'Check out my cricket batting analysis!')
        
        if not email:
            return jsonify({
                'success': False,
                'error': 'Missing email',
                'message': 'Email address is required'
            }), 400
        
        # Check if user owns this analysis
        if not analysis_service.can_user_access_analysis(analysis_id, current_user.id, require_owner=True):
            return jsonify({
                'success': False, 
                'error': 'Permission denied',
                'message': 'You do not have permission to share this analysis'
            }), 403
        
        # Create a share token first
        share_token = secrets.token_urlsafe(16)
        expires_at = datetime.datetime.now() + datetime.timedelta(days=7)  # Short expiration for email shares
        
        analysis_service.save_share_settings(
            analysis_id=analysis_id,
            user_id=current_user.id,
            share_token=share_token,
            is_public=False,  # Email shares are not public by default
            expires_at=expires_at,
            allow_download=True,
            allow_feedback=False
        )
        
        share_url = url_for('analysis.get_shared_analysis', share_token=share_token, _external=True)
        
        # Send email (implementation would depend on your email service)
        # For now, we'll just log it
        logger.info(f"Would send email to {email} with share URL {share_url} and message: {message}")
        
        # In a real implementation, you would call an email service here
        
        return jsonify({
            'success': True,
            'message': f'Analysis shared with {email}'
        }), 200
        
    except Exception as e:
        logger.exception(f"Error sharing via email: {str(e)}")
        return jsonify({
            'success': False,
            'error': 'Failed to share via email',
            'message': str(e)
        }), 500

@analysis_bp.route('/<analysis_id>/export', methods=['POST'])
@jwt_required_with_user()
def export_analysis(current_user, analysis_id):
    """Export analysis as PDF or image"""
    try:
        analysis_service = get_analysis_service()
        storage_service = get_storage_service()
        
        # Parse request data
        data = request.get_json() or {}
        format_type = data.get('format', 'pdf')
        
        if format_type not in ['pdf', 'image']:
            return jsonify({
                'success': False,
                'error': 'Invalid format',
                'message': 'Format must be either "pdf" or "image"'
            }), 400
        
        # Check if user can access this analysis
        if not analysis_service.can_user_access_analysis(analysis_id, current_user.id):
            return jsonify({
                'success': False, 
                'error': 'Permission denied',
                'message': 'You do not have permission to export this analysis'
            }), 403
        
        # Get analysis data
        analysis_data = analysis_service.get_analysis(analysis_id)
        if not analysis_data:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': 'The requested analysis could not be found'
            }), 404
        
        # Generate export file (implementation would depend on how you generate PDFs/images)
        # For now, we'll just create a placeholder URL
        export_filename = f"analysis_{analysis_id}_{format_type}_{int(datetime.datetime.now().timestamp())}"
        
        # In a real implementation, you would generate the PDF or image here
        # Then store it using your storage service
        
        download_url = f"/exports/{export_filename}.{format_type}"
        
        return jsonify({
            'success': True,
            'data': {
                'downloadUrl': download_url
            }
        }), 200
        
    except Exception as e:
        logger.exception(f"Error exporting analysis: {str(e)}")
        return jsonify({
            'success': False,
            'error': 'Failed to export analysis',
            'message': str(e)
        }), 500

@analysis_bp.route('/<analysis_id>/share/stats', methods=['GET'])
@jwt_required_with_user()
def get_share_stats(current_user, analysis_id):
    """Get sharing statistics for an analysis"""
    try:
        analysis_service = get_analysis_service()
        
        # Check if user owns this analysis
        if not analysis_service.can_user_access_analysis(analysis_id, current_user.id, require_owner=True):
            return jsonify({
                'success': False, 
                'error': 'Permission denied',
                'message': 'You do not have permission to access share stats for this analysis'
            }), 403
        
        # Get share statistics
        stats = analysis_service.get_share_stats(analysis_id)
        
        return jsonify({
            'success': True,
            'data': stats
        }), 200
        
    except Exception as e:
        logger.exception(f"Error getting share stats: {str(e)}")
        return jsonify({
            'success': False,
            'error': 'Failed to get share statistics',
            'message': str(e)
        }), 500

@analysis_bp.route('/<analysis_id>/angle-feedback', methods=['GET'])
@jwt_required_with_user()
def get_angle_feedback(analysis_id, current_user):
    """
    DEPRECATED: Old angle feedback endpoint - redirects to Gemini AI feedback
    Use /gemini-feedback endpoint instead for intelligent coaching
    """
    return jsonify({
        'success': False,
        'deprecated': True,
        'message': 'This endpoint has been deprecated. Use /api/analysis/{id}/gemini-feedback for AI coaching',
        'redirect_to': f'/api/analysis/{analysis_id}/gemini-feedback'
    }), 410  # HTTP 410 Gone

@analysis_bp.route('/<analysis_id>/simple-feedback', methods=['GET'])
@jwt_required_with_user()
def get_simple_feedback(analysis_id, current_user):
    """
    DEPRECATED: Old simple feedback endpoint - redirects to Gemini AI feedback
    Use /gemini-feedback endpoint instead for intelligent coaching
    """
    return jsonify({
        'success': False,
        'deprecated': True,
        'message': 'This endpoint has been deprecated. Use /api/analysis/{id}/gemini-feedback for AI coaching',
        'redirect_to': f'/api/analysis/{analysis_id}/gemini-feedback'
    }), 410  # HTTP 410 Gone

@analysis_bp.route('/<analysis_id>/gemini-feedback', methods=['GET', 'OPTIONS'])
@jwt_required_with_user()
def get_gemini_feedback(analysis_id, current_user=None):
    """Get intelligent AI coaching feedback powered by Gemini"""
    # Handle OPTIONS preflight request
    if request.method == 'OPTIONS':
        return jsonify({}), 200

    # current_user will be None for OPTIONS requests
    if current_user is None:
        return jsonify({'error': 'Authentication required'}), 401

    try:
        # Get analysis object from database
        from app.models.analysis import Analysis
        analysis = Analysis.objects(id=analysis_id, user=current_user.id).first()

        if not analysis:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': 'Analysis not found or access denied'
            }), 404

        # Check if analysis is completed
        if analysis.status != 'completed':
            return jsonify({
                'success': False,
                'error': 'Analysis not ready',
                'message': 'Analysis must be completed before generating AI feedback'
            }), 400

        # Check if feedback already exists and is recent (cache for 24 hours)
        if analysis.gemini_feedback and analysis.gemini_generated_at:
            age_hours = (datetime.datetime.now() - analysis.gemini_generated_at).total_seconds() / 3600
            if age_hours < 24:
                logger.info(f"Returning cached Gemini feedback for analysis {analysis_id}")
                return jsonify({
                    'success': True,
                    'message': 'Gemini feedback retrieved from cache',
                    'feedback': analysis.gemini_feedback,
                    'cached': True,
                    'generated_at': analysis.gemini_generated_at.isoformat()
                }), 200

        # Get previous analyses for progress context
        previous_analyses = Analysis.objects(
            user=current_user.id,
            status='completed',
            created_at__lt=analysis.created_at
        ).order_by('-created_at').limit(5)

        # Generate Gemini feedback
        from app.ai.gemini_feedback_service import GeminiFeedbackService
        gemini_service = GeminiFeedbackService()

        logger.info(f"Generating new Gemini feedback for analysis {analysis_id}")
        feedback = gemini_service.generate_intelligent_feedback(
            analysis=analysis,
            image_path=analysis.file_path,
            user=current_user,
            previous_analyses=list(previous_analyses)
        )

        # Save feedback to analysis document
        analysis.gemini_feedback = feedback
        analysis.gemini_generated_at = datetime.datetime.now()
        analysis.save()

        logger.info(f"Successfully generated and saved Gemini feedback for analysis {analysis_id}")

        return jsonify({
            'success': True,
            'message': 'Gemini feedback generated successfully',
            'feedback': feedback,
            'cached': False
        }), 200

    except ValueError as e:
        # API key not configured or invalid JSON
        logger.error(f"Gemini feedback configuration error: {e}")
        return jsonify({
            'success': False,
            'error': 'Configuration error',
            'message': str(e)
        }), 500

    except Exception as e:
        logger.error(f"Gemini feedback error: {e}", exc_info=True)
        return jsonify({
            'success': False,
            'error': 'Failed to generate Gemini feedback',
            'message': 'An unexpected error occurred. Please try again later.',
            'details': str(e)
        }), 500

@analysis_bp.route('/<analysis_id>/gemini-feedback', methods=['DELETE'])
@jwt_required_with_user()
def clear_gemini_feedback_cache(analysis_id, current_user):
    """Clear cached Gemini feedback to force regeneration"""
    try:
        from app.models.analysis import Analysis
        analysis = Analysis.objects(id=analysis_id, user=current_user.id).first()

        if not analysis:
            return jsonify({
                'success': False,
                'error': 'Analysis not found',
                'message': 'Analysis not found or access denied'
            }), 404

        # Clear cached feedback
        analysis.gemini_feedback = None
        analysis.gemini_generated_at = None
        analysis.save()

        return jsonify({
            'success': True,
            'message': 'Gemini feedback cache cleared. Request feedback again to regenerate.'
        }), 200

    except Exception as e:
        logger.error(f"Clear Gemini feedback cache error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to clear cache',
            'message': str(e)
        }), 500