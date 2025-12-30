"""
User Model
"""

import datetime
from mongoengine import Document, EmbeddedDocument, fields
from werkzeug.security import generate_password_hash, check_password_hash
from flask_jwt_extended import create_access_token, create_refresh_token

class PlayerStats(EmbeddedDocument):
    """Embedded document for player statistics"""
    total_analyses = fields.IntField(default=0)
    favorite_shots = fields.ListField(fields.StringField(), default=list)
    avg_technique_score = fields.FloatField(default=0.0)
    avg_balance_score = fields.FloatField(default=0.0)
    avg_timing_score = fields.FloatField(default=0.0)
    avg_power_score = fields.FloatField(default=0.0)
    avg_accuracy_score = fields.FloatField(default=0.0)
    overall_rating = fields.FloatField(default=0.0)
    improvement_rate = fields.FloatField(default=0.0)
    last_analysis_date = fields.DateTimeField()
    preferred_stance = fields.StringField(choices=['Right-handed', 'Left-handed'])
    playing_level = fields.StringField(
        choices=['Beginner', 'Intermediate', 'Advanced', 'Professional'],
        default='Beginner'
    )

class CricketProfile(EmbeddedDocument):
    """Embedded document for cricket-specific profile information"""
    position = fields.StringField(
        choices=['Batsman', 'Bowler', 'All-rounder', 'Wicket-keeper']
    )
    batting_style = fields.StringField(
        choices=['Right-hand bat', 'Left-hand bat']
    )
    bowling_style = fields.StringField(
        choices=[
            'Right-arm fast', 'Left-arm fast', 'Right-arm medium',
            'Left-arm medium', 'Right-arm off-spin', 'Left-arm orthodox',
            'Right-arm leg-spin', 'Left-arm leg-spin'
        ]
    )
    years_playing = fields.IntField(min_value=0, max_value=50)
    team_name = fields.StringField(max_length=100)
    coach_name = fields.StringField(max_length=100)
    goals = fields.ListField(fields.StringField(), default=list)
    strengths = fields.ListField(fields.StringField(), default=list)
    weaknesses = fields.ListField(fields.StringField(), default=list)

class Preferences(EmbeddedDocument):
    """User preferences and settings"""
    notifications_enabled = fields.BooleanField(default=True)
    email_notifications = fields.BooleanField(default=True)
    analysis_auto_save = fields.BooleanField(default=True)
    preferred_feedback_detail = fields.StringField(
        choices=['Basic', 'Detailed', 'Advanced'],
        default='Detailed'
    )
    theme = fields.StringField(choices=['Light', 'Dark'], default='Light')
    language = fields.StringField(default='en')
    timezone = fields.StringField(default='UTC')

class User(Document):
    """User model with comprehensive cricket player information"""
    
    # Basic authentication fields
    email = fields.EmailField(required=True, unique=True)
    username = fields.StringField(required=True, unique=True, min_length=3, max_length=50)
    password_hash = fields.StringField(required=True)
    
    # Personal information
    first_name = fields.StringField(required=True, max_length=50)
    last_name = fields.StringField(required=True, max_length=50)
    date_of_birth = fields.DateTimeField()
    gender = fields.StringField(choices=['Male', 'Female', 'Other'])
    phone = fields.StringField(max_length=20)
    country = fields.StringField(max_length=50)
    profile_image = fields.StringField()  # URL or file path
    bio = fields.StringField(max_length=500)
    
    # Account management
    is_active = fields.BooleanField(default=True)
    is_verified = fields.BooleanField(default=False)
    is_premium = fields.BooleanField(default=False)
    role = fields.StringField(
        choices=['player', 'coach', 'admin'],
        default='player'
    )
    
    # Cricket-specific information
    cricket_profile = fields.EmbeddedDocumentField(CricketProfile)
    player_stats = fields.EmbeddedDocumentField(PlayerStats, default=PlayerStats)
    preferences = fields.EmbeddedDocumentField(Preferences, default=Preferences)
    
    # Timestamps
    created_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    updated_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    last_login = fields.DateTimeField()
    last_activity = fields.DateTimeField()
    
    # Security and verification
    verification_token = fields.StringField()
    password_reset_token = fields.StringField()
    password_reset_expires = fields.DateTimeField()
    
    # Relationships
    analyses = fields.ListField(fields.ReferenceField('Analysis'))
    favorite_analyses = fields.ListField(fields.ReferenceField('Analysis'))
    
    meta = {
        'collection': 'users',
        'indexes': [
            'email',
            'username',
            'created_at',
            ('email', 'is_active'),
            ('role', 'is_active')
        ]
    }
    
    def __repr__(self):
        return f'<User {self.username}>'
    
    def set_password(self, password):
        """Set password hash"""
        self.password_hash = generate_password_hash(password)
        self.updated_at = datetime.datetime.utcnow()
    
    def check_password(self, password):
        """Check password against hash"""
        return check_password_hash(self.password_hash, password)
    
    def generate_tokens(self):
        """Generate access and refresh tokens"""
        additional_claims = {
            'role': self.role,
            'is_premium': self.is_premium,
            'user_id': str(self.id)
        }
        
        access_token = create_access_token(
            identity=str(self.id),
            additional_claims=additional_claims
        )
        refresh_token = create_refresh_token(
            identity=str(self.id),
            additional_claims=additional_claims
        )
        
        return {
            'access_token': access_token,
            'refresh_token': refresh_token
        }
    
    def update_last_activity(self):
        """Update last activity timestamp"""
        self.last_activity = datetime.datetime.utcnow()
        self.save()
    
    def update_stats(self, analysis_result):
        """Update player statistics based on new analysis"""
        if not self.player_stats:
            self.player_stats = PlayerStats()
        
        stats = self.player_stats
        stats.total_analyses += 1
        stats.last_analysis_date = datetime.datetime.utcnow()
        
        # Update score averages - handle different input types
        scores = None
        if hasattr(analysis_result, 'technique_scores') and analysis_result.technique_scores:
            # Analysis object with technique_scores
            ts = analysis_result.technique_scores
            scores = {
                'technique': ts.technique_score,
                'balance': ts.balance_score,
                'timing': ts.timing_score,
                'power': ts.power_score,
                'accuracy': ts.accuracy_score
            }
        elif hasattr(analysis_result, 'scores'):
            # Dictionary-like object with scores
            scores = analysis_result.scores
        elif isinstance(analysis_result, dict):
            # Direct dictionary
            scores = analysis_result
        
        if scores:
            total = stats.total_analyses
            
            stats.avg_technique_score = (
                (stats.avg_technique_score * (total - 1) + scores.get('technique', 0)) / total
            )
            stats.avg_balance_score = (
                (stats.avg_balance_score * (total - 1) + scores.get('balance', 0)) / total
            )
            stats.avg_timing_score = (
                (stats.avg_timing_score * (total - 1) + scores.get('timing', 0)) / total
            )
            stats.avg_power_score = (
                (stats.avg_power_score * (total - 1) + scores.get('power', 0)) / total
            )
            stats.avg_accuracy_score = (
                (stats.avg_accuracy_score * (total - 1) + scores.get('accuracy', 0)) / total
            )
            
            # Calculate overall rating
            stats.overall_rating = (
                stats.avg_technique_score * 0.25 +
                stats.avg_balance_score * 0.20 +
                stats.avg_timing_score * 0.20 +
                stats.avg_power_score * 0.20 +
                stats.avg_accuracy_score * 0.15
            )
        
        self.updated_at = datetime.datetime.utcnow()
        self.save()
    
    def get_improvement_trend(self, days=30):
        """Calculate improvement trend over specified period"""
        try:
            # Import at function level to avoid circular imports
            from mongoengine import Q
            
            cutoff_date = datetime.datetime.utcnow() - datetime.timedelta(days=days)
            
            # Use dynamic import to avoid circular dependency
            Analysis = self._get_analysis_model()
            
            recent_analyses = Analysis.objects(
                user=self,
                created_at__gte=cutoff_date,
                status='completed'
            ).order_by('created_at')
            
            if len(recent_analyses) < 2:
                return 0.0
            
            # Calculate trend based on overall scores
            scores = [a.overall_score for a in recent_analyses if a.overall_score is not None]
            if len(scores) < 2:
                return 0.0
            
            # Simple linear trend calculation
            improvement = (scores[-1] - scores[0]) / len(scores)
            return round(improvement, 2)
        except Exception as e:
            # Log error but don't break the function
            import logging
            logging.getLogger(__name__).error(f"Error calculating improvement trend: {e}")
            return 0.0
    
    def _get_analysis_model(self):
        """Get Analysis model dynamically to avoid circular imports"""
        try:
            from .analysis import Analysis
            return Analysis
        except ImportError:
            # Handle case where Analysis model is not available
            from mongoengine import Document
            return Document
    
    def to_dict(self, include_sensitive=False):
        """Convert user to dictionary"""
        data = {
            'id': str(self.id),
            'username': self.username,
            'email': self.email if include_sensitive else None,
            'first_name': self.first_name,
            'last_name': self.last_name,
            'profile_image': self.profile_image,
            'bio': self.bio,
            'role': self.role,
            'is_premium': self.is_premium,
            'cricket_profile': self.cricket_profile.to_mongo() if self.cricket_profile else None,
            'player_stats': self.player_stats.to_mongo() if self.player_stats else None,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'last_activity': self.last_activity.isoformat() if self.last_activity else None
        }
        
        if include_sensitive:
            data.update({
                'phone': self.phone,
                'country': self.country,
                'date_of_birth': self.date_of_birth.isoformat() if self.date_of_birth else None,
                'preferences': self.preferences.to_mongo() if self.preferences else None,
                'is_verified': self.is_verified,
                'last_login': self.last_login.isoformat() if self.last_login else None
            })
        
        return data
    
    @classmethod
    def find_by_email(cls, email):
        """Find user by email"""
        return cls.objects(email=email).first()
    
    @classmethod
    def find_by_username(cls, username):
        """Find user by username"""
        return cls.objects(username=username).first()
    
    def save(self, *args, **kwargs):
        """Override save to update timestamp"""
        self.updated_at = datetime.datetime.utcnow()
        return super().save(*args, **kwargs)