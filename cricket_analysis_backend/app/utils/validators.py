"""
Input Validation Utilities
"""

import re
import mimetypes
from typing import Any, Dict, List, Optional, Tuple, Union
from email_validator import validate_email, EmailNotValidError
from werkzeug.datastructures import FileStorage
from flask import current_app
import logging

# Disable python-magic on Windows due to TensorFlow conflicts
# Use mimetypes library instead for MIME type detection
MAGIC_AVAILABLE = False

logger = logging.getLogger(__name__)


class ValidationError(Exception):
    """Custom validation error"""
    pass


class InputValidator:
    """Comprehensive input validation class"""
    
    # Password requirements
    PASSWORD_MIN_LENGTH = 8
    PASSWORD_MAX_LENGTH = 128
    PASSWORD_PATTERN = re.compile(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]')
    
    # Username requirements
    USERNAME_PATTERN = re.compile(r'^[a-zA-Z0-9_]{3,50}$')
    
    # Name requirements
    NAME_PATTERN = re.compile(r'^[a-zA-Z\s\'-]{1,50}$')
    
    # Phone number pattern (international format)
    PHONE_PATTERN = re.compile(r'^\+?[1-9]\d{1,14}$')
    
    # File security patterns
    DANGEROUS_EXTENSIONS = {
        'exe', 'bat', 'cmd', 'com', 'pif', 'scr', 'vbs', 'js', 'jar',
        'php', 'asp', 'aspx', 'jsp', 'py', 'rb', 'pl', 'sh'
    }
    
    ALLOWED_IMAGE_MIMES = {
        'image/jpeg', 'image/png', 'image/gif', 'image/webp'
    }
    
    ALLOWED_VIDEO_MIMES = {
        'video/mp4', 'video/avi', 'video/mov', 'video/wmv', 'video/flv'
    }

    @staticmethod
    def validate_string(value: Any, field_name: str, min_length: int = 1, 
                        max_length: int = 255, pattern: Optional[re.Pattern] = None,
                        required: bool = True) -> str:
        """
        Validate string input
        
        Args:
            value: Input value to validate
            field_name: Name of the field for error messages
            min_length: Minimum length
            max_length: Maximum length
            pattern: Regex pattern to match
            required: Whether field is required
            
        Returns:
            Cleaned string value
            
        Raises:
            ValidationError: If validation fails
        """
        if not required and (value is None or value == ''):
            return ''
        
        if not isinstance(value, str):
            raise ValidationError(f"{field_name} must be a string")
        
        # Strip whitespace and check length
        cleaned_value = value.strip()
        
        if required and not cleaned_value:
            raise ValidationError(f"{field_name} is required")
        
        if len(cleaned_value) < min_length:
            raise ValidationError(f"{field_name} must be at least {min_length} characters")
        
        if len(cleaned_value) > max_length:
            raise ValidationError(f"{field_name} must be no more than {max_length} characters")
        
        # Check pattern if provided
        if pattern and not pattern.match(cleaned_value):
            raise ValidationError(f"{field_name} format is invalid")
        
        # Check for potential XSS/injection attempts
        if InputValidator._contains_suspicious_content(cleaned_value):
            raise ValidationError(f"{field_name} contains invalid characters")
        
        return cleaned_value

    @staticmethod
    def validate_email(email: Any) -> str:
        """
        Validate email address
        
        Args:
            email: Email to validate
            
        Returns:
            Normalized email address
            
        Raises:
            ValidationError: If email is invalid
        """
        if not isinstance(email, str):
            raise ValidationError("Email must be a string")
        
        try:
            # Use email-validator library for comprehensive validation
            validated_email = validate_email(email.strip().lower())
            return validated_email.email
        except EmailNotValidError as e:
            raise ValidationError(f"Invalid email address: {str(e)}")

    @staticmethod
    def validate_password(password: Any) -> str:
        """
        Validate password strength
        
        Args:
            password: Password to validate
            
        Returns:
            Password (unchanged)
            
        Raises:
            ValidationError: If password is weak
        """
        if not isinstance(password, str):
            raise ValidationError("Password must be a string")
        
        if len(password) < InputValidator.PASSWORD_MIN_LENGTH:
            raise ValidationError(f"Password must be at least {InputValidator.PASSWORD_MIN_LENGTH} characters")
        
        if len(password) > InputValidator.PASSWORD_MAX_LENGTH:
            raise ValidationError(f"Password must be no more than {InputValidator.PASSWORD_MAX_LENGTH} characters")
        
        # Check complexity requirements
        if not re.search(r'[a-z]', password):
            raise ValidationError("Password must contain at least one lowercase letter")
        
        if not re.search(r'[A-Z]', password):
            raise ValidationError("Password must contain at least one uppercase letter")
        
        if not re.search(r'\d', password):
            raise ValidationError("Password must contain at least one digit")
        
        if not re.search(r'[@$!%*?&]', password):
            raise ValidationError("Password must contain at least one special character (@$!%*?&)")
        
        return password

    @staticmethod
    def validate_username(username: Any) -> str:
        """Validate username"""
        cleaned = InputValidator.validate_string(
            username, "Username", 3, 50, InputValidator.USERNAME_PATTERN
        )
        return cleaned

    @staticmethod
    def validate_name(name: Any, field_name: str = "Name") -> str:
        """Validate person name"""
        cleaned = InputValidator.validate_string(
            name, field_name, 1, 50, InputValidator.NAME_PATTERN
        )
        return cleaned

    @staticmethod
    def validate_phone(phone: Any, required: bool = False) -> str:
        """Validate phone number"""
        if not required and (phone is None or phone == ''):
            return ''
        
        cleaned = InputValidator.validate_string(
            phone, "Phone", 1, 20, InputValidator.PHONE_PATTERN, required
        )
        return cleaned

    @staticmethod
    def validate_integer(value: Any, field_name: str, min_value: Optional[int] = None,
                        max_value: Optional[int] = None, required: bool = True) -> Optional[int]:
        """Validate integer input"""
        if not required and (value is None or value == ''):
            return None
        
        try:
            int_value = int(value)
        except (ValueError, TypeError):
            raise ValidationError(f"{field_name} must be an integer")
        
        if min_value is not None and int_value < min_value:
            raise ValidationError(f"{field_name} must be at least {min_value}")
        
        if max_value is not None and int_value > max_value:
            raise ValidationError(f"{field_name} must be no more than {max_value}")
        
        return int_value

    @staticmethod
    def validate_float(value: Any, field_name: str, min_value: Optional[float] = None,
                      max_value: Optional[float] = None, required: bool = True) -> Optional[float]:
        """Validate float input"""
        if not required and (value is None or value == ''):
            return None
        
        try:
            float_value = float(value)
        except (ValueError, TypeError):
            raise ValidationError(f"{field_name} must be a number")
        
        if min_value is not None and float_value < min_value:
            raise ValidationError(f"{field_name} must be at least {min_value}")
        
        if max_value is not None and float_value > max_value:
            raise ValidationError(f"{field_name} must be no more than {max_value}")
        
        return float_value

    @staticmethod
    def validate_file(file: FileStorage, max_size: int = 16 * 1024 * 1024,
                     allowed_types: Optional[List[str]] = None) -> Tuple[bool, str]:
        """
        Comprehensive file validation
        
        Args:
            file: File to validate
            max_size: Maximum file size in bytes
            allowed_types: List of allowed MIME types
            
        Returns:
            Tuple of (is_valid, error_message)
        """
        try:
            if not file or not file.filename:
                return False, "No file provided"
            
            # Check filename for dangerous extensions
            filename = file.filename.lower()
            extension = filename.split('.')[-1] if '.' in filename else ''
            
            if extension in InputValidator.DANGEROUS_EXTENSIONS:
                return False, f"File type '{extension}' is not allowed for security reasons"
            
            # Check file size
            file.seek(0, 2)  # Seek to end
            size = file.tell()
            file.seek(0)  # Reset position
            
            if size > max_size:
                return False, f"File too large. Maximum size: {max_size / (1024*1024):.1f}MB"
            
            if size == 0:
                return False, "File is empty"
            
            # MIME type validation using python-magic or fallback
            try:
                file_content = file.read(2048)  # Read first 2KB for magic number detection
                file.seek(0)  # Reset position
                
                detected_mime = None
                
                if MAGIC_AVAILABLE:
                    try:
                        detected_mime = magic.from_buffer(file_content, mime=True)
                    except Exception as e:
                        logger.warning(f"Magic library failed: {e}")
                        detected_mime = None
                
                # Fallback to mimetypes library
                if not detected_mime:
                    detected_mime, _ = mimetypes.guess_type(filename)
                    if not detected_mime:
                        # Additional fallback based on file extension
                        ext = filename.split('.')[-1].lower() if '.' in filename else ''
                        mime_map = {
                            'jpg': 'image/jpeg', 'jpeg': 'image/jpeg',
                            'png': 'image/png', 'gif': 'image/gif',
                            'mp4': 'video/mp4', 'avi': 'video/x-msvideo',
                            'mov': 'video/quicktime', 'webp': 'image/webp'
                        }
                        detected_mime = mime_map.get(ext, 'application/octet-stream')
                
                # If allowed types specified, check against them
                if allowed_types and detected_mime:
                    if detected_mime not in allowed_types:
                        return False, f"File type '{detected_mime}' is not allowed"
                
                # Additional security checks
                if detected_mime and detected_mime.startswith('application/') and detected_mime not in {
                    'application/pdf', 'application/json'
                }:
                    return False, "Executable files are not allowed"
                
            except Exception as e:
                logger.warning(f"Could not detect file MIME type: {e}")
                # Continue with extension-based validation
                pass
            
            return True, "File is valid"
            
        except Exception as e:
            logger.error(f"File validation error: {e}")
            return False, "File validation failed"

    @staticmethod
    def _contains_suspicious_content(value: str) -> bool:
        """Check for potential XSS/injection attempts"""
        suspicious_patterns = [
            r'<script[^>]*>',
            r'javascript:',
            r'vbscript:',
            r'onload\s*=',
            r'onerror\s*=',
            r'onclick\s*=',
            r'eval\s*\(',
            r'expression\s*\(',
            r'<iframe[^>]*>',
            r'<object[^>]*>',
            r'<embed[^>]*>',
            r'\bUNION\b.*\bSELECT\b',
            r'\bDROP\b.*\bTABLE\b',
            r'\bINSERT\b.*\bINTO\b',
            r'\bUPDATE\b.*\bSET\b',
            r'\bDELETE\b.*\bFROM\b',
        ]
        
        for pattern in suspicious_patterns:
            if re.search(pattern, value, re.IGNORECASE):
                return True
        
        return False

    @staticmethod
    def sanitize_filename(filename: str) -> str:
        """Sanitize filename for safe storage"""
        # Remove path components
        filename = filename.split('/')[-1].split('\\')[-1]
        
        # Remove dangerous characters
        filename = re.sub(r'[^a-zA-Z0-9._-]', '_', filename)
        
        # Limit length
        if len(filename) > 255:
            name, ext = filename.rsplit('.', 1) if '.' in filename else (filename, '')
            filename = name[:250] + ('.' + ext if ext else '')
        
        return filename

    @staticmethod
    def validate_cricket_data(data: Dict[str, Any]) -> Dict[str, Any]:
        """Validate cricket-specific data"""
        validated = {}
        
        # Cricket position
        if 'position' in data:
            position = data['position']
            valid_positions = {'Batsman', 'Bowler', 'All-rounder', 'Wicket-keeper'}
            if position not in valid_positions:
                raise ValidationError(f"Invalid cricket position. Must be one of: {', '.join(valid_positions)}")
            validated['position'] = position
        
        # Batting style
        if 'batting_style' in data:
            style = data['batting_style']
            valid_styles = {'Right-hand bat', 'Left-hand bat'}
            if style not in valid_styles:
                raise ValidationError(f"Invalid batting style. Must be one of: {', '.join(valid_styles)}")
            validated['batting_style'] = style
        
        # Years playing
        if 'years_playing' in data:
            validated['years_playing'] = InputValidator.validate_integer(
                data['years_playing'], "Years playing", 0, 50, False
            )
        
        return validated