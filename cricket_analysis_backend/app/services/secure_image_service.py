"""
Secure Image Service with Authorization and Caching
"""

import os
import logging
import hashlib
import mimetypes
from typing import Dict, Any, Optional, Tuple, BinaryIO
from datetime import datetime, timedelta
from flask import current_app, send_file, Response
from werkzeug.utils import secure_filename
from PIL import Image, ImageOps
import io
from pathlib import Path

from app.models.analysis import Analysis
from app.models.user import User

logger = logging.getLogger(__name__)


class SecureImageService:
    """Enterprise image service with security, authorization, and optimization"""
    
    def __init__(self):
        self.allowed_extensions = {'.jpg', '.jpeg', '.png', '.gif', '.webp'}
        self.max_file_size = 50 * 1024 * 1024  # 50MB
        self.thumbnail_sizes = {
            'small': (150, 150),
            'medium': (300, 300),
            'large': (800, 600)
        }
        self.cache_duration = timedelta(hours=24)
    
    def serve_analysis_image(self, analysis_id: str, user_id: str, 
                           image_type: str = 'original', 
                           thumbnail_size: str = 'medium') -> Tuple[bool, Any, Dict[str, str]]:
        """
        Securely serve analysis images with proper authorization
        
        Args:
            analysis_id: Analysis ID
            user_id: Requesting user ID
            image_type: 'original', 'processed', 'thumbnail'
            thumbnail_size: 'small', 'medium', 'large'
            
        Returns:
            Tuple of (success, file_response_or_error, headers)
        """
        try:
            # 1. Authorization check
            auth_result = self._check_image_access_permission(analysis_id, user_id)
            if not auth_result[0]:
                return False, auth_result[1], {}
            
            analysis = auth_result[2]
            
            # 2. Get file path based on image type
            file_path = self._get_image_path(analysis, image_type)
            if not file_path:
                return False, {'error': 'Image not found', 'message': 'The requested image does not exist'}, {}
            
            # 3. Security validation
            security_check = self._validate_file_security(file_path)
            if not security_check[0]:
                logger.warning(f"Security validation failed for file: {file_path}")
                return False, security_check[1], {}
            
            # 4. Generate or serve thumbnail if requested
            if image_type == 'thumbnail':
                return self._serve_thumbnail(file_path, thumbnail_size, analysis_id)
            
            # 5. Serve original/processed image
            return self._serve_secure_image(file_path, analysis_id)
            
        except Exception as e:
            logger.error(f"Error serving image: {e}")
            return False, {'error': 'Image service error', 'message': 'Unable to serve image'}, {}
    
    def serve_profile_image(self, user_id: str, requesting_user_id: str, 
                          thumbnail_size: str = 'medium') -> Tuple[bool, Any, Dict[str, str]]:
        """
        Serve user profile images with privacy controls
        
        Args:
            user_id: Target user ID
            requesting_user_id: Requesting user ID
            thumbnail_size: Thumbnail size
            
        Returns:
            Tuple of (success, file_response_or_error, headers)
        """
        try:
            # Check if requesting user can view profile
            if user_id != requesting_user_id:
                # Check if profile is public or users are connected
                privacy_check = self._check_profile_privacy(user_id, requesting_user_id)
                if not privacy_check:
                    return False, {'error': 'Access denied', 'message': 'Profile image access denied'}, {}
            
            user = User.objects(id=user_id).first()
            if not user or not user.profile_image:
                # Return default profile image
                return self._serve_default_profile_image(thumbnail_size)
            
            file_path = user.profile_image
            if not os.path.isabs(file_path):
                file_path = os.path.join(current_app.config.get('UPLOAD_FOLDER', 'uploads'), file_path)
            
            # Security validation
            security_check = self._validate_file_security(file_path)
            if not security_check[0]:
                return self._serve_default_profile_image(thumbnail_size)
            
            # Serve thumbnail
            return self._serve_thumbnail(file_path, thumbnail_size, f"profile_{user_id}")
            
        except Exception as e:
            logger.error(f"Error serving profile image: {e}")
            return self._serve_default_profile_image(thumbnail_size)
    
    def _check_image_access_permission(self, analysis_id: str, user_id: str) -> Tuple[bool, Dict[str, str], Optional[Analysis]]:
        """Check if user can access analysis image"""
        try:
            analysis = Analysis.objects(id=analysis_id).first()
            if not analysis:
                return False, {'error': 'Analysis not found', 'message': 'Analysis does not exist'}, None
            
            # Check ownership
            if str(analysis.user.id) == user_id:
                return True, {'message': 'Access granted'}, analysis
            
            # Check if user is admin
            user = User.objects(id=user_id).first()
            if user and user.role == 'admin':
                return True, {'message': 'Admin access granted'}, analysis
            
            # Check if analysis is shared (implement sharing logic here)
            if getattr(analysis, 'is_shared', False):
                # Additional sharing permission checks would go here
                return True, {'message': 'Shared access granted'}, analysis
            
            return False, {'error': 'Access denied', 'message': 'You do not have permission to view this image'}, None
            
        except Exception as e:
            logger.error(f"Error checking image access permission: {e}")
            return False, {'error': 'Authorization error', 'message': 'Unable to verify permissions'}, None
    
    def _get_image_path(self, analysis: Analysis, image_type: str) -> Optional[str]:
        """Get the file path for the requested image type"""
        try:
            if image_type == 'original':
                return analysis.file_path
            elif image_type == 'processed':
                # Look for processed image (with pose overlays, etc.)
                base_path = os.path.splitext(analysis.file_path)[0]
                processed_path = f"{base_path}_processed.jpg"
                if os.path.exists(processed_path):
                    return processed_path
                return analysis.file_path  # Fallback to original
            elif image_type == 'thumbnail':
                return analysis.file_path  # Will be converted to thumbnail
            
            return None
            
        except Exception as e:
            logger.error(f"Error getting image path: {e}")
            return None
    
    def _validate_file_security(self, file_path: str) -> Tuple[bool, Dict[str, str]]:
        """Validate file security and existence"""
        try:
            # Check if file exists
            if not os.path.exists(file_path):
                return False, {'error': 'File not found', 'message': 'The requested file does not exist'}
            
            # Security: Ensure file is within allowed directories
            upload_folder = current_app.config.get('UPLOAD_FOLDER', 'uploads')
            abs_upload_folder = os.path.abspath(upload_folder)
            abs_file_path = os.path.abspath(file_path)
            
            if not abs_file_path.startswith(abs_upload_folder):
                logger.warning(f"Path traversal attempt detected: {file_path}")
                return False, {'error': 'Invalid file path', 'message': 'Access denied'}
            
            # Check file extension
            file_extension = os.path.splitext(file_path)[1].lower()
            if file_extension not in self.allowed_extensions:
                return False, {'error': 'Invalid file type', 'message': 'File type not supported'}
            
            # Check file size
            file_size = os.path.getsize(file_path)
            if file_size > self.max_file_size:
                return False, {'error': 'File too large', 'message': 'File size exceeds limit'}
            
            # Check MIME type
            mime_type, _ = mimetypes.guess_type(file_path)
            if not mime_type or not mime_type.startswith('image/'):
                return False, {'error': 'Invalid file type', 'message': 'File is not a valid image'}
            
            return True, {'message': 'File validation passed'}
            
        except Exception as e:
            logger.error(f"Error validating file security: {e}")
            return False, {'error': 'Validation error', 'message': 'Unable to validate file'}
    
    def _serve_thumbnail(self, file_path: str, size: str, cache_key: str) -> Tuple[bool, Any, Dict[str, str]]:
        """Generate and serve image thumbnail with caching"""
        try:
            if size not in self.thumbnail_sizes:
                size = 'medium'
            
            target_size = self.thumbnail_sizes[size]
            
            # Generate thumbnail cache path
            cache_dir = os.path.join(current_app.config.get('UPLOAD_FOLDER', 'uploads'), 'thumbnails', size)
            os.makedirs(cache_dir, exist_ok=True)
            
            # Create cache filename based on file hash and size
            file_hash = self._get_file_hash(file_path)
            cache_filename = f"{cache_key}_{file_hash}_{size}.jpg"
            cache_path = os.path.join(cache_dir, cache_filename)
            
            # Check if thumbnail exists and is recent
            if os.path.exists(cache_path):
                cache_age = datetime.now() - datetime.fromtimestamp(os.path.getmtime(cache_path))
                if cache_age < self.cache_duration:
                    return self._serve_cached_image(cache_path)
            
            # Generate thumbnail
            with Image.open(file_path) as image:
                # Convert RGBA to RGB if necessary
                if image.mode in ('RGBA', 'LA', 'P'):
                    background = Image.new('RGB', image.size, (255, 255, 255))
                    if image.mode == 'P':
                        image = image.convert('RGBA')
                    background.paste(image, mask=image.split()[-1] if image.mode == 'RGBA' else None)
                    image = background
                
                # Auto-orient based on EXIF
                image = ImageOps.exif_transpose(image)
                
                # Create thumbnail maintaining aspect ratio
                image.thumbnail(target_size, Image.Resampling.LANCZOS)
                
                # Create a new image with the exact target size (padding if needed)
                thumbnail = Image.new('RGB', target_size, (255, 255, 255))
                paste_position = (
                    (target_size[0] - image.size[0]) // 2,
                    (target_size[1] - image.size[1]) // 2
                )
                thumbnail.paste(image, paste_position)
                
                # Save thumbnail
                thumbnail.save(cache_path, 'JPEG', quality=85, optimize=True)
            
            return self._serve_cached_image(cache_path)
            
        except Exception as e:
            logger.error(f"Error generating thumbnail: {e}")
            # Fallback to original image
            return self._serve_secure_image(file_path, cache_key)
    
    def _serve_secure_image(self, file_path: str, cache_key: str) -> Tuple[bool, Any, Dict[str, str]]:
        """Serve image with security headers and caching"""
        try:
            # Get MIME type
            mime_type, _ = mimetypes.guess_type(file_path)
            if not mime_type:
                mime_type = 'image/jpeg'
            
            # Security headers
            headers = {
                'Content-Type': mime_type,
                'Cache-Control': 'private, max-age=86400',  # 24 hours
                'X-Content-Type-Options': 'nosniff',
                'Content-Security-Policy': "default-src 'none'",
                'X-Frame-Options': 'DENY'
            }
            
            # ETag for caching
            etag = self._get_file_hash(file_path)[:16]
            headers['ETag'] = f'"{etag}"'
            
            return True, send_file(file_path, mimetype=mime_type), headers
            
        except Exception as e:
            logger.error(f"Error serving secure image: {e}")
            return False, {'error': 'Image service error', 'message': 'Unable to serve image'}, {}
    
    def _serve_cached_image(self, cache_path: str) -> Tuple[bool, Any, Dict[str, str]]:
        """Serve cached image with appropriate headers"""
        return self._serve_secure_image(cache_path, "cached")
    
    def _serve_default_profile_image(self, size: str) -> Tuple[bool, Any, Dict[str, str]]:
        """Serve default profile image"""
        try:
            # Create simple default profile image
            if size not in self.thumbnail_sizes:
                size = 'medium'
            
            target_size = self.thumbnail_sizes[size]
            
            # Generate default image
            default_image = Image.new('RGB', target_size, (200, 200, 200))
            
            # Save to memory buffer
            buffer = io.BytesIO()
            default_image.save(buffer, format='JPEG', quality=85)
            buffer.seek(0)
            
            headers = {
                'Content-Type': 'image/jpeg',
                'Cache-Control': 'public, max-age=86400',  # 24 hours
                'X-Content-Type-Options': 'nosniff'
            }
            
            return True, Response(buffer.getvalue(), mimetype='image/jpeg'), headers
            
        except Exception as e:
            logger.error(f"Error serving default profile image: {e}")
            return False, {'error': 'Image service error', 'message': 'Unable to serve default image'}, {}
    
    def _get_file_hash(self, file_path: str) -> str:
        """Get MD5 hash of file for caching"""
        try:
            hash_md5 = hashlib.md5()
            with open(file_path, "rb") as f:
                for chunk in iter(lambda: f.read(4096), b""):
                    hash_md5.update(chunk)
            return hash_md5.hexdigest()
        except:
            return str(hash(file_path))
    
    def _check_profile_privacy(self, user_id: str, requesting_user_id: str) -> bool:
        """Check if requesting user can view profile (implement based on your privacy model)"""
        # This is a placeholder - implement based on your privacy requirements
        # For now, allow all authenticated users to view profiles
        return True
    
    def optimize_image(self, file_path: str, max_width: int = 1920, max_height: int = 1080, quality: int = 85) -> str:
        """
        Optimize image for storage and serving
        
        Args:
            file_path: Path to the image file
            max_width: Maximum width in pixels
            max_height: Maximum height in pixels
            quality: JPEG quality (1-100)
            
        Returns:
            Path to optimized image
        """
        try:
            with Image.open(file_path) as image:
                # Auto-orient based on EXIF
                image = ImageOps.exif_transpose(image)
                
                # Convert RGBA to RGB if necessary
                if image.mode in ('RGBA', 'LA', 'P'):
                    background = Image.new('RGB', image.size, (255, 255, 255))
                    if image.mode == 'P':
                        image = image.convert('RGBA')
                    background.paste(image, mask=image.split()[-1] if image.mode == 'RGBA' else None)
                    image = background
                
                # Resize if too large
                if image.size[0] > max_width or image.size[1] > max_height:
                    image.thumbnail((max_width, max_height), Image.Resampling.LANCZOS)
                
                # Generate optimized filename
                base_path = os.path.splitext(file_path)[0]
                optimized_path = f"{base_path}_optimized.jpg"
                
                # Save optimized image
                image.save(optimized_path, 'JPEG', quality=quality, optimize=True)
                
                logger.info(f"Image optimized: {file_path} -> {optimized_path}")
                return optimized_path
                
        except Exception as e:
            logger.error(f"Error optimizing image: {e}")
            return file_path  # Return original on error


# Global service instance
secure_image_service = SecureImageService()