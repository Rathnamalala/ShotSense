"""
Storage Service for handling file uploads and cloud storage
"""

import os
import uuid
import hashlib
import logging
from typing import Dict, Any, Optional, Tuple, List
from pathlib import Path
import boto3
from botocore.exceptions import ClientError, NoCredentialsError
from flask import current_app
from werkzeug.utils import secure_filename
from werkzeug.datastructures import FileStorage
from PIL import Image
import cv2

logger = logging.getLogger(__name__)

class StorageService:
    """Service for handling file storage operations"""
    
    def __init__(self):
        self.use_s3 = current_app.config.get('USE_S3', False)
        self.upload_folder = current_app.config.get('UPLOAD_FOLDER', 'uploads')
        self.max_file_size = current_app.config.get('MAX_CONTENT_LENGTH', 16 * 1024 * 1024)
        self.allowed_extensions = current_app.config.get('ALLOWED_EXTENSIONS', [])
        
        # Ensure upload directory exists
        Path(self.upload_folder).mkdir(parents=True, exist_ok=True)
        
        # Initialize S3 client if enabled
        self.s3_client = None
        self.s3_bucket = None
        
        if self.use_s3:
            self._initialize_s3()
    
    def _initialize_s3(self):
        """Initialize S3 client"""
        try:
            self.s3_client = boto3.client(
                's3',
                aws_access_key_id=current_app.config.get('AWS_ACCESS_KEY_ID'),
                aws_secret_access_key=current_app.config.get('AWS_SECRET_ACCESS_KEY'),
                region_name=current_app.config.get('AWS_S3_REGION', 'us-east-1')
            )
            self.s3_bucket = current_app.config.get('AWS_S3_BUCKET')
            
            # Test S3 connection
            self.s3_client.head_bucket(Bucket=self.s3_bucket)
            logger.info("S3 storage initialized successfully")
            
        except (ClientError, NoCredentialsError) as e:
            logger.error(f"Failed to initialize S3: {e}")
            self.use_s3 = False
            logger.info("Falling back to local storage")
    
    def upload_file(self, file: FileStorage, user_id: str, 
                   file_type: str = 'analysis') -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Upload a file (image or video)
        
        Args:
            file: File to upload
            user_id: ID of the user uploading
            file_type: Type of file ('analysis', 'profile', etc.)
            
        Returns:
            Tuple of (success, message, file_info)
        """
        try:
            # Validate file
            validation_result = self._validate_file(file)
            if not validation_result[0]:
                return validation_result[0], validation_result[1], None
            
            # Generate unique filename
            filename = self._generate_unique_filename(file.filename)
            
            # Create file path structure
            file_path = self._create_file_path(user_id, file_type, filename)
            
            # Process and save file
            processed_file_info = self._process_and_save_file(file, file_path)
            
            if not processed_file_info:
                return False, "Failed to process and save file", None
            
            # Upload to S3 if enabled
            file_url = None
            if self.use_s3:
                upload_success, s3_url = self._upload_to_s3(file_path, processed_file_info['s3_key'])
                if upload_success:
                    file_url = s3_url
                else:
                    logger.warning("S3 upload failed, using local storage")
            
            # Prepare file information
            file_info = {
                'filename': filename,
                'original_filename': file.filename,
                'file_path': file_path,
                'file_url': file_url,
                'file_size': processed_file_info['file_size'],
                'file_type': self._get_file_type(filename),
                'mime_type': file.mimetype,
                'dimensions': processed_file_info.get('dimensions'),
                'duration': processed_file_info.get('duration'),
                'hash': processed_file_info.get('hash'),
                'metadata': processed_file_info.get('metadata', {})
            }
            
            logger.info(f"File uploaded successfully: {filename} for user {user_id}")
            
            return True, "File uploaded successfully", file_info
            
        except Exception as e:
            logger.error(f"Error uploading file: {e}")
            return False, f"Upload failed: {str(e)}", None
    
    def _validate_file(self, file: FileStorage) -> Tuple[bool, str]:
        """Comprehensive file validation with security checks"""
        from app.utils.validators import InputValidator
        
        # Basic validation
        if not file or not file.filename:
            return False, "No file provided"
        
        # Sanitize filename
        safe_filename = InputValidator.sanitize_filename(file.filename)
        
        # Check file extension
        if not self._allowed_file(safe_filename):
            return False, f"File type not allowed. Allowed types: {', '.join(self.allowed_extensions)}"
        
        # Determine allowed MIME types based on file type
        allowed_mimes = None
        file_ext = safe_filename.lower().split('.')[-1] if '.' in safe_filename else ''
        
        if file_ext in ['jpg', 'jpeg', 'png', 'gif', 'webp']:
            allowed_mimes = list(InputValidator.ALLOWED_IMAGE_MIMES)
        elif file_ext in ['mp4', 'avi', 'mov', 'wmv', 'flv']:
            allowed_mimes = list(InputValidator.ALLOWED_VIDEO_MIMES)
        
        # Comprehensive file validation
        is_valid, error_msg = InputValidator.validate_file(
            file, 
            max_size=self.max_file_size,
            allowed_types=allowed_mimes
        )
        
        if not is_valid:
            return False, error_msg
        
        # Additional security checks for images
        if file_ext in ['jpg', 'jpeg', 'png', 'gif', 'webp']:
            try:
                # Validate image file integrity
                from PIL import Image
                file.seek(0)
                with Image.open(file) as img:
                    img.verify()  # Verify it's a valid image
                file.seek(0)  # Reset for further processing
            except Exception as e:
                logger.error(f"Image validation failed: {e}")
                return False, "Invalid image file"
        
        return True, "File is valid"
    
    def _allowed_file(self, filename: str) -> bool:
        """Check if file extension is allowed"""
        return '.' in filename and \
               filename.rsplit('.', 1)[1].lower() in self.allowed_extensions
    
    def _generate_unique_filename(self, original_filename: str) -> str:
        """Generate unique filename while preserving extension"""
        ext = original_filename.rsplit('.', 1)[1].lower() if '.' in original_filename else ''
        unique_id = str(uuid.uuid4())
        return f"{unique_id}.{ext}" if ext else unique_id
    
    def _create_file_path(self, user_id: str, file_type: str, filename: str) -> str:
        """Create organized file path"""
        # Organize by user and file type
        relative_path = os.path.join(file_type, user_id[:2], user_id[2:4], filename)
        full_path = os.path.join(self.upload_folder, relative_path)
        
        # Ensure directory exists
        os.makedirs(os.path.dirname(full_path), exist_ok=True)
        
        return full_path
    
    def _process_and_save_file(self, file: FileStorage, file_path: str) -> Optional[Dict[str, Any]]:
        """Process and save file with metadata extraction"""
        try:
            # Save original file
            file.save(file_path)
            
            # Get file info
            file_size = os.path.getsize(file_path)
            file_hash = self._calculate_file_hash(file_path)
            
            # Extract metadata based on file type
            metadata = {}
            dimensions = None
            duration = None
            
            file_type = self._get_file_type(file_path)
            
            if file_type == 'image':
                dimensions, image_metadata = self._process_image(file_path)
                metadata.update(image_metadata)
            elif file_type == 'video':
                dimensions, duration, video_metadata = self._process_video(file_path)
                metadata.update(video_metadata)
            
            # Generate S3 key
            s3_key = file_path.replace(self.upload_folder, '').lstrip(os.sep).replace(os.sep, '/')
            
            return {
                'file_size': file_size,
                'hash': file_hash,
                'dimensions': dimensions,
                'duration': duration,
                'metadata': metadata,
                's3_key': s3_key
            }
            
        except Exception as e:
            logger.error(f"Error processing file: {e}")
            # Clean up file on error
            if os.path.exists(file_path):
                os.remove(file_path)
            return None
    
    def _process_image(self, file_path: str) -> Tuple[Optional[Dict[str, int]], Dict[str, Any]]:
        """Process image file and extract metadata"""
        try:
            with Image.open(file_path) as img:
                dimensions = {'width': img.width, 'height': img.height}
                
                # Extract EXIF data
                metadata = {
                    'format': img.format,
                    'mode': img.mode,
                    'has_transparency': 'transparency' in img.info
                }
                
                # Get EXIF data if available
                if hasattr(img, '_getexif') and img._getexif():
                    exif = img._getexif()
                    if exif:
                        metadata['exif'] = {k: v for k, v in exif.items() 
                                          if isinstance(v, (str, int, float))}
                
                # Create thumbnail if image is large
                if img.width > 800 or img.height > 800:
                    self._create_thumbnail(file_path, img)
                
                return dimensions, metadata
                
        except Exception as e:
            logger.error(f"Error processing image: {e}")
            return None, {}
    
    def _process_video(self, file_path: str) -> Tuple[Optional[Dict[str, int]], Optional[float], Dict[str, Any]]:
        """Process video file and extract metadata"""
        try:
            cap = cv2.VideoCapture(file_path)
            
            if not cap.isOpened():
                return None, None, {}
            
            # Get video properties
            width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
            height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
            fps = cap.get(cv2.CAP_PROP_FPS)
            frame_count = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
            
            dimensions = {'width': width, 'height': height}
            duration = frame_count / fps if fps > 0 else None
            
            metadata = {
                'fps': fps,
                'frame_count': frame_count,
                'codec': int(cap.get(cv2.CAP_PROP_FOURCC))
            }
            
            # Extract first frame as thumbnail
            ret, frame = cap.read()
            if ret:
                self._create_video_thumbnail(file_path, frame)
            
            cap.release()
            
            return dimensions, duration, metadata
            
        except Exception as e:
            logger.error(f"Error processing video: {e}")
            return None, None, {}
    
    def _create_thumbnail(self, file_path: str, img: Image.Image):
        """Create thumbnail for image"""
        try:
            thumbnail_path = file_path.rsplit('.', 1)[0] + '_thumb.jpg'
            img.thumbnail((300, 300), Image.Resampling.LANCZOS)
            img.save(thumbnail_path, 'JPEG', quality=85)
        except Exception as e:
            logger.error(f"Error creating thumbnail: {e}")
    
    def _create_video_thumbnail(self, file_path: str, frame):
        """Create thumbnail from video frame"""
        try:
            thumbnail_path = file_path.rsplit('.', 1)[0] + '_thumb.jpg'
            cv2.imwrite(thumbnail_path, frame)
        except Exception as e:
            logger.error(f"Error creating video thumbnail: {e}")
    
    def _calculate_file_hash(self, file_path: str) -> str:
        """Calculate SHA-256 hash of file"""
        try:
            hash_sha256 = hashlib.sha256()
            with open(file_path, "rb") as f:
                for chunk in iter(lambda: f.read(4096), b""):
                    hash_sha256.update(chunk)
            return hash_sha256.hexdigest()
        except Exception as e:
            logger.error(f"Error calculating file hash: {e}")
            return ""
    
    def _get_file_type(self, filename: str) -> str:
        """Determine file type from extension"""
        if '.' not in filename:
            return 'unknown'
        
        ext = filename.rsplit('.', 1)[1].lower()
        
        image_extensions = ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp']
        video_extensions = ['mp4', 'avi', 'mov', 'wmv', 'flv', 'webm']
        
        if ext in image_extensions:
            return 'image'
        elif ext in video_extensions:
            return 'video'
        else:
            return 'unknown'
    
    def _upload_to_s3(self, local_file_path: str, s3_key: str) -> Tuple[bool, Optional[str]]:
        """Upload file to S3"""
        try:
            if not self.s3_client or not self.s3_bucket:
                return False, None
            
            # Upload file
            self.s3_client.upload_file(
                local_file_path,
                self.s3_bucket,
                s3_key,
                ExtraArgs={
                    'ContentType': self._get_content_type(local_file_path),
                    'ACL': 'private'  # Files are private by default
                }
            )
            
            # Generate pre-signed URL (valid for 1 hour)
            url = self.s3_client.generate_presigned_url(
                'get_object',
                Params={'Bucket': self.s3_bucket, 'Key': s3_key},
                ExpiresIn=3600
            )
            
            return True, url
            
        except ClientError as e:
            logger.error(f"Error uploading to S3: {e}")
            return False, None
    
    def _get_content_type(self, file_path: str) -> str:
        """Get content type for file"""
        ext = file_path.rsplit('.', 1)[1].lower() if '.' in file_path else ''
        
        content_types = {
            'jpg': 'image/jpeg',
            'jpeg': 'image/jpeg',
            'png': 'image/png',
            'gif': 'image/gif',
            'mp4': 'video/mp4',
            'avi': 'video/x-msvideo',
            'mov': 'video/quicktime'
        }
        
        return content_types.get(ext, 'application/octet-stream')
    
    def get_file_url(self, file_path: str, expiration: int = 3600) -> Optional[str]:
        """Get URL for accessing file"""
        try:
            if self.use_s3 and self.s3_client:
                # Generate S3 pre-signed URL
                s3_key = file_path.replace(self.upload_folder, '').lstrip(os.sep).replace(os.sep, '/')
                url = self.s3_client.generate_presigned_url(
                    'get_object',
                    Params={'Bucket': self.s3_bucket, 'Key': s3_key},
                    ExpiresIn=expiration
                )
                return url
            else:
                # Return local file path (would need web server configuration)
                return f"/files/{file_path.replace(self.upload_folder, '').lstrip(os.sep)}"
                
        except Exception as e:
            logger.error(f"Error generating file URL: {e}")
            return None
    
    def delete_file(self, file_path: str) -> bool:
        """Delete file from storage"""
        try:
            # Delete from S3 if enabled
            if self.use_s3 and self.s3_client:
                s3_key = file_path.replace(self.upload_folder, '').lstrip(os.sep).replace(os.sep, '/')
                self.s3_client.delete_object(Bucket=self.s3_bucket, Key=s3_key)
            
            # Delete local file
            if os.path.exists(file_path):
                os.remove(file_path)
                
                # Also delete thumbnail if it exists
                thumbnail_path = file_path.rsplit('.', 1)[0] + '_thumb.jpg'
                if os.path.exists(thumbnail_path):
                    os.remove(thumbnail_path)
            
            return True
            
        except Exception as e:
            logger.error(f"Error deleting file: {e}")
            return False
    
    def list_user_files(self, user_id: str, file_type: str = None) -> List[Dict[str, Any]]:
        """List files for a user"""
        try:
            user_folder = os.path.join(self.upload_folder, file_type or 'analysis', user_id[:2], user_id[2:4])
            
            if not os.path.exists(user_folder):
                return []
            
            files = []
            for filename in os.listdir(user_folder):
                if filename.endswith('_thumb.jpg'):
                    continue  # Skip thumbnails
                
                file_path = os.path.join(user_folder, filename)
                if os.path.isfile(file_path):
                    file_info = {
                        'filename': filename,
                        'file_path': file_path,
                        'file_size': os.path.getsize(file_path),
                        'created_at': os.path.getctime(file_path),
                        'file_type': self._get_file_type(filename)
                    }
                    files.append(file_info)
            
            return sorted(files, key=lambda x: x['created_at'], reverse=True)
            
        except Exception as e:
            logger.error(f"Error listing user files: {e}")
            return []
    
    def get_storage_stats(self) -> Dict[str, Any]:
        """Get storage statistics"""
        try:
            stats = {
                'storage_type': 's3' if self.use_s3 else 'local',
                'upload_folder': self.upload_folder,
                'max_file_size': self.max_file_size,
                'allowed_extensions': self.allowed_extensions
            }
            
            # Calculate local storage usage
            if os.path.exists(self.upload_folder):
                total_size = 0
                file_count = 0
                
                for root, dirs, files in os.walk(self.upload_folder):
                    for file in files:
                        file_path = os.path.join(root, file)
                        total_size += os.path.getsize(file_path)
                        file_count += 1
                
                stats.update({
                    'local_storage_used': total_size,
                    'local_file_count': file_count,
                    'local_storage_used_mb': round(total_size / (1024 * 1024), 2)
                })
            
            return stats
            
        except Exception as e:
            logger.error(f"Error getting storage stats: {e}")
            return {}
    
    def cleanup_orphaned_files(self, dry_run: bool = True) -> Dict[str, Any]:
        """Clean up orphaned files (files not referenced in database)"""
        try:
            from app.models.analysis import Analysis
            
            # Get all file paths from database
            db_files = set()
            for analysis in Analysis.objects.only('file_path'):
                if analysis.file_path:
                    db_files.add(analysis.file_path)
            
            # Scan local files
            orphaned_files = []
            total_size = 0
            
            for root, dirs, files in os.walk(self.upload_folder):
                for file in files:
                    if file.endswith('_thumb.jpg'):
                        continue
                    
                    file_path = os.path.join(root, file)
                    if file_path not in db_files:
                        file_size = os.path.getsize(file_path)
                        orphaned_files.append({
                            'path': file_path,
                            'size': file_size,
                            'created': os.path.getctime(file_path)
                        })
                        total_size += file_size
            
            # Delete files if not dry run
            deleted_count = 0
            if not dry_run:
                for orphaned_file in orphaned_files:
                    if self.delete_file(orphaned_file['path']):
                        deleted_count += 1
            
            return {
                'orphaned_files_found': len(orphaned_files),
                'total_orphaned_size': total_size,
                'total_orphaned_size_mb': round(total_size / (1024 * 1024), 2),
                'deleted_count': deleted_count,
                'dry_run': dry_run
            }
            
        except Exception as e:
            logger.error(f"Error cleaning up orphaned files: {e}")
            return {'error': str(e)}