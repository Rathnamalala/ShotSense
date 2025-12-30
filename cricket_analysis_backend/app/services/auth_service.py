"""
Authentication Service
"""

import datetime
import logging
import secrets
import hashlib
from typing import Dict, Optional, Any, Tuple
from flask import current_app
from flask_jwt_extended import create_access_token, create_refresh_token, get_jwt_identity, get_jwt
from mongoengine import DoesNotExist, ValidationError
from app.models.user import User

logger = logging.getLogger(__name__)

class AuthService:
    """Service for handling authentication and user management"""
    
    @staticmethod
    def register_user(user_data: Dict[str, Any]) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Register a new user
        
        Args:
            user_data: Dictionary containing user registration data
            
        Returns:
            Tuple of (success, message, user_data)
        """
        try:
            # Import validation utilities
            from app.utils.validators import InputValidator, ValidationError
            
            # Validate and sanitize input data
            try:
                validated_data = {}
                
                # Validate email
                validated_data['email'] = InputValidator.validate_email(user_data.get('email', ''))
                
                # Validate username
                validated_data['username'] = InputValidator.validate_username(user_data.get('username', ''))
                
                # Validate password
                validated_data['password'] = InputValidator.validate_password(user_data.get('password', ''))
                
                # Validate names
                validated_data['first_name'] = InputValidator.validate_name(
                    user_data.get('first_name', ''), 'First name'
                )
                validated_data['last_name'] = InputValidator.validate_name(
                    user_data.get('last_name', ''), 'Last name'
                )
                
                # Validate optional fields
                if 'phone' in user_data:
                    validated_data['phone'] = InputValidator.validate_phone(
                        user_data['phone'], required=False
                    )
                
                if 'cricket_profile' in user_data:
                    validated_data['cricket_profile'] = InputValidator.validate_cricket_data(
                        user_data['cricket_profile']
                    )
                
                # Copy other safe fields
                for field in ['country', 'date_of_birth', 'gender']:
                    if field in user_data:
                        validated_data[field] = user_data[field]
                        
            except ValidationError as e:
                return False, str(e), None
            
            # Check if user already exists
            if User.find_by_email(validated_data['email']):
                return False, "User with this email already exists", None
            
            if User.find_by_username(validated_data['username']):
                return False, "Username already taken", None
            
            # Create new user with validated data
            user = User(
                email=validated_data['email'],
                username=validated_data['username'],
                first_name=validated_data['first_name'],
                last_name=validated_data['last_name'],
                phone=validated_data.get('phone', ''),
                country=validated_data.get('country', ''),
                date_of_birth=validated_data.get('date_of_birth'),
                gender=validated_data.get('gender')
            )
            
            # Set password
            user.set_password(validated_data['password'])
            
            # Generate verification token
            user.verification_token = secrets.token_urlsafe(32)
            
            # Set cricket profile if provided
            cricket_profile_data = validated_data.get('cricket_profile', {})
            if cricket_profile_data:
                from app.models.user import CricketProfile
                cricket_profile = CricketProfile(**cricket_profile_data)
                user.cricket_profile = cricket_profile
            
            # Save user
            user.save()
            
            logger.info(f"New user registered: {user.email}")
            
            return True, "User registered successfully", user.to_dict()
            
        except ValidationError as e:
            logger.error(f"Validation error during user registration: {e}")
            return False, f"Validation error: {str(e)}", None
        except Exception as e:
            logger.error(f"Error during user registration: {e}")
            return False, "Registration failed due to server error", None
    
    @staticmethod
    def authenticate_user(email_or_username: str, password: str) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Authenticate user login
        
        Args:
            email_or_username: User's email or username
            password: User's password
            
        Returns:
            Tuple of (success, message, user_data_with_tokens)
        """
        try:
            # Find user by email or username
            user = None
            if '@' in email_or_username:
                user = User.find_by_email(email_or_username.lower().strip())
            else:
                user = User.find_by_username(email_or_username.strip())
            
            if not user:
                return False, "Invalid credentials", None
            
            # Check if user is active
            if not user.is_active:
                return False, "Account is deactivated", None
            
            # Verify password
            if not user.check_password(password):
                logger.warning(f"Failed login attempt for user: {user.email}")
                return False, "Invalid credentials", None
            
            # Update last login
            user.last_login = datetime.datetime.utcnow()
            user.update_last_activity()
            
            # Generate tokens
            tokens = user.generate_tokens()
            
            # Prepare user data
            user_data = user.to_dict(include_sensitive=True)
            user_data.update(tokens)
            
            logger.info(f"User logged in successfully: {user.email}")
            
            return True, "Login successful", user_data
            
        except Exception as e:
            logger.error(f"Error during user authentication: {e}")
            return False, "Authentication failed due to server error", None
    
    @staticmethod
    def refresh_token(current_user_id: str) -> Tuple[bool, str, Optional[Dict[str, str]]]:
        """
        Refresh user access token
        
        Args:
            current_user_id: Current user's ID from JWT
            
        Returns:
            Tuple of (success, message, new_tokens)
        """
        try:
            user = User.objects(id=current_user_id).first()
            if not user or not user.is_active:
                return False, "User not found or inactive", None
            
            # Generate new tokens
            tokens = user.generate_tokens()
            
            # Update last activity
            user.update_last_activity()
            
            return True, "Token refreshed successfully", tokens
            
        except Exception as e:
            logger.error(f"Error refreshing token: {e}")
            return False, "Token refresh failed", None
    
    @staticmethod
    def get_user_profile(user_id: str) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Get user profile data
        
        Args:
            user_id: User's ID
            
        Returns:
            Tuple of (success, message, user_data)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found", None
            
            return True, "Profile retrieved successfully", user.to_dict(include_sensitive=True)
            
        except Exception as e:
            logger.error(f"Error retrieving user profile: {e}")
            return False, "Failed to retrieve profile", None
    
    @staticmethod
    def update_user_profile(user_id: str, update_data: Dict[str, Any]) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Update user profile
        
        Args:
            user_id: User's ID
            update_data: Data to update
            
        Returns:
            Tuple of (success, message, updated_user_data)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found", None
            
            # Fields that can be updated
            updatable_fields = [
                'first_name', 'last_name', 'phone', 'country', 'date_of_birth',
                'gender', 'bio', 'profile_image'
            ]
            
            # Update basic fields
            for field in updatable_fields:
                if field in update_data and update_data[field] is not None:
                    setattr(user, field, update_data[field])
            
            # Update cricket profile
            if 'cricket_profile' in update_data:
                cricket_data = update_data['cricket_profile']
                if user.cricket_profile:
                    # Update existing cricket profile
                    for key, value in cricket_data.items():
                        if hasattr(user.cricket_profile, key):
                            setattr(user.cricket_profile, key, value)
                else:
                    # Create new cricket profile
                    from app.models.user import CricketProfile
                    user.cricket_profile = CricketProfile(**cricket_data)
            
            # Update preferences
            if 'preferences' in update_data:
                preferences_data = update_data['preferences']
                if user.preferences:
                    for key, value in preferences_data.items():
                        if hasattr(user.preferences, key):
                            setattr(user.preferences, key, value)
                else:
                    from app.models.user import Preferences
                    user.preferences = Preferences(**preferences_data)
            
            user.save()
            
            logger.info(f"User profile updated: {user.email}")
            
            return True, "Profile updated successfully", user.to_dict(include_sensitive=True)
            
        except ValidationError as e:
            logger.error(f"Validation error updating profile: {e}")
            return False, f"Validation error: {str(e)}", None
        except Exception as e:
            logger.error(f"Error updating user profile: {e}")
            return False, "Failed to update profile", None
    
    @staticmethod
    def change_password(user_id: str, current_password: str, new_password: str) -> Tuple[bool, str]:
        """
        Change user password
        
        Args:
            user_id: User's ID
            current_password: Current password
            new_password: New password
            
        Returns:
            Tuple of (success, message)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found"
            
            # Verify current password
            if not user.check_password(current_password):
                return False, "Current password is incorrect"
            
            # Validate new password
            from app.utils.validators import InputValidator
            try:
                new_password = InputValidator.validate_password(new_password)
            except Exception as e:
                return False, str(e)
            
            # Set new password
            user.set_password(new_password)
            user.save()
            
            logger.info(f"Password changed for user: {user.email}")
            
            return True, "Password changed successfully"
            
        except Exception as e:
            logger.error(f"Error changing password: {e}")
            return False, "Failed to change password"
    
    @staticmethod
    def request_password_reset(email: str) -> Tuple[bool, str, Optional[str]]:
        """
        Request password reset
        
        Args:
            email: User's email
            
        Returns:
            Tuple of (success, message, reset_token)
        """
        try:
            user = User.find_by_email(email.lower().strip())
            if not user:
                # Don't reveal if email exists or not
                return True, "If the email exists, reset instructions have been sent", None
            
            # Generate reset token
            reset_token = secrets.token_urlsafe(32)
            user.password_reset_token = reset_token
            user.password_reset_expires = datetime.datetime.utcnow() + datetime.timedelta(hours=1)
            user.save()
            
            logger.info(f"Password reset requested for user: {user.email}")
            
            return True, "Reset instructions sent", reset_token
            
        except Exception as e:
            logger.error(f"Error requesting password reset: {e}")
            return False, "Failed to process reset request", None
    
    @staticmethod
    def reset_password(reset_token: str, new_password: str) -> Tuple[bool, str]:
        """
        Reset password using reset token
        
        Args:
            reset_token: Password reset token
            new_password: New password
            
        Returns:
            Tuple of (success, message)
        """
        try:
            user = User.objects(password_reset_token=reset_token).first()
            if not user:
                return False, "Invalid reset token"
            
            # Check if token is expired
            if user.password_reset_expires < datetime.datetime.utcnow():
                return False, "Reset token has expired"
            
            # Validate new password
            from app.utils.validators import InputValidator
            try:
                new_password = InputValidator.validate_password(new_password)
            except Exception as e:
                return False, str(e)
            
            # Set new password and clear reset token
            user.set_password(new_password)
            user.password_reset_token = None
            user.password_reset_expires = None
            user.save()
            
            logger.info(f"Password reset completed for user: {user.email}")
            
            return True, "Password reset successfully"
            
        except Exception as e:
            logger.error(f"Error resetting password: {e}")
            return False, "Failed to reset password"
    
    @staticmethod
    def verify_email(verification_token: str) -> Tuple[bool, str]:
        """
        Verify user email
        
        Args:
            verification_token: Email verification token
            
        Returns:
            Tuple of (success, message)
        """
        try:
            user = User.objects(verification_token=verification_token).first()
            if not user:
                return False, "Invalid verification token"
            
            user.is_verified = True
            user.verification_token = None
            user.save()
            
            logger.info(f"Email verified for user: {user.email}")
            
            return True, "Email verified successfully"
            
        except Exception as e:
            logger.error(f"Error verifying email: {e}")
            return False, "Failed to verify email"
    
    @staticmethod
    def deactivate_user(user_id: str) -> Tuple[bool, str]:
        """
        Deactivate user account
        
        Args:
            user_id: User's ID
            
        Returns:
            Tuple of (success, message)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found"
            
            user.is_active = False
            user.save()
            
            logger.info(f"User account deactivated: {user.email}")
            
            return True, "Account deactivated successfully"
            
        except Exception as e:
            logger.error(f"Error deactivating user: {e}")
            return False, "Failed to deactivate account"
    
    
    @staticmethod
    def get_user_stats(user_id: str) -> Dict[str, Any]:
        """
        Get user statistics
        
        Args:
            user_id: User's ID
            
        Returns:
            Dictionary of user statistics
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {}
            
            from app.models.analysis import Analysis
            
            # Get analysis statistics
            analysis_stats = Analysis.get_user_stats(user)
            
            # Combine with user stats
            stats = {
                'user_id': str(user.id),
                'username': user.username,
                'join_date': user.created_at.isoformat() if user.created_at else None,
                'last_activity': user.last_activity.isoformat() if user.last_activity else None,
                'is_premium': user.is_premium,
                'player_stats': user.player_stats.to_mongo() if user.player_stats else {},
                'analysis_stats': analysis_stats,
                'improvement_trend': user.get_improvement_trend()
            }
            
            return stats
            
        except Exception as e:
            logger.error(f"Error getting user stats: {e}")
            return {}
    
    @staticmethod
    def check_user_permissions(user_id: str, required_role: str = None, 
                             required_premium: bool = False) -> Tuple[bool, str, Optional[User]]:
        """
        Check user permissions
        
        Args:
            user_id: User's ID
            required_role: Required role (if any)
            required_premium: Whether premium is required
            
        Returns:
            Tuple of (has_permission, message, user_object)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found", None
            
            if not user.is_active:
                return False, "User account is inactive", None
            
            if required_role and user.role != required_role:
                return False, f"Requires {required_role} role", None
            
            if required_premium and not user.is_premium:
                return False, "Requires premium subscription", None
            
            return True, "Permission granted", user
            
        except Exception as e:
            logger.error(f"Error checking user permissions: {e}")
            return False, "Permission check failed", None
    
    @staticmethod
    def refresh_token_with_refresh_token(refresh_token: str) -> Tuple[bool, str, Optional[Dict[str, str]]]:
        """
        Refresh access token using refresh token
        
        Args:
            refresh_token: Refresh token from frontend
            
        Returns:
            Tuple of (success, message, new_tokens)
        """
        try:
            from flask_jwt_extended import decode_token
            
            # Decode the refresh token
            try:
                decoded_token = decode_token(refresh_token)
                user_id = decoded_token['sub']
            except Exception as e:
                logger.warning(f"Invalid refresh token: {e}")
                return False, "Invalid or expired refresh token", None
            
            # Find the user
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found", None
            
            # Check if user is still active
            if not user.is_active:
                return False, "User account is inactive", None
            
            # Update last activity
            user.update_last_activity()
            
            # Generate new tokens
            tokens = user.generate_tokens()
            
            logger.info(f"Token refreshed successfully for user: {user.email}")
            return True, "Token refreshed successfully", tokens
            
        except Exception as e:
            logger.error(f"Error refreshing token: {e}")
            return False, "Token refresh failed", None