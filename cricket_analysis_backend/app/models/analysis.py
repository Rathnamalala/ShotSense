"""
Analysis Model
"""

import datetime
from mongoengine import Document, EmbeddedDocument, fields

class PoseLandmark(EmbeddedDocument):
    """Individual pose landmark with coordinates and visibility"""
    x = fields.FloatField(required=True)
    y = fields.FloatField(required=True)
    z = fields.FloatField(default=0.0)
    visibility = fields.FloatField(min_value=0.0, max_value=1.0, default=1.0)

class PoseData(EmbeddedDocument):
    """Complete pose landmark data"""
    # Head and face landmarks
    nose = fields.EmbeddedDocumentField(PoseLandmark)
    left_eye = fields.EmbeddedDocumentField(PoseLandmark)
    right_eye = fields.EmbeddedDocumentField(PoseLandmark)
    left_ear = fields.EmbeddedDocumentField(PoseLandmark)
    right_ear = fields.EmbeddedDocumentField(PoseLandmark)
    
    # Upper body landmarks
    left_shoulder = fields.EmbeddedDocumentField(PoseLandmark)
    right_shoulder = fields.EmbeddedDocumentField(PoseLandmark)
    left_elbow = fields.EmbeddedDocumentField(PoseLandmark)
    right_elbow = fields.EmbeddedDocumentField(PoseLandmark)
    left_wrist = fields.EmbeddedDocumentField(PoseLandmark)
    right_wrist = fields.EmbeddedDocumentField(PoseLandmark)
    
    # Core landmarks
    left_hip = fields.EmbeddedDocumentField(PoseLandmark)
    right_hip = fields.EmbeddedDocumentField(PoseLandmark)
    
    # Lower body landmarks
    left_knee = fields.EmbeddedDocumentField(PoseLandmark)
    right_knee = fields.EmbeddedDocumentField(PoseLandmark)
    left_ankle = fields.EmbeddedDocumentField(PoseLandmark)
    right_ankle = fields.EmbeddedDocumentField(PoseLandmark)
    
    # Additional cricket-specific landmarks
    left_foot = fields.EmbeddedDocumentField(PoseLandmark)
    right_foot = fields.EmbeddedDocumentField(PoseLandmark)
    
    # Pose quality metrics
    overall_confidence = fields.FloatField(min_value=0.0, max_value=1.0)
    landmarks_detected = fields.IntField(default=0)
    pose_quality_score = fields.FloatField(min_value=0.0, max_value=100.0)

class AngleAnalysis(EmbeddedDocument):
    """Biomechanical angle analysis"""
    # Upper body angles
    left_shoulder_angle = fields.FloatField()
    right_shoulder_angle = fields.FloatField()
    left_elbow_angle = fields.FloatField()
    right_elbow_angle = fields.FloatField()
    spine_angle = fields.FloatField()
    head_angle = fields.FloatField()
    
    # Lower body angles
    left_hip_angle = fields.FloatField()
    right_hip_angle = fields.FloatField()
    left_knee_angle = fields.FloatField()
    right_knee_angle = fields.FloatField()
    left_ankle_angle = fields.FloatField()
    right_ankle_angle = fields.FloatField()
    
    # Cricket-specific angles
    batting_stance_angle = fields.FloatField()
    bat_swing_angle = fields.FloatField()
    weight_distribution = fields.FloatField()  # -1 (all left) to 1 (all right)
    balance_score = fields.FloatField(min_value=0.0, max_value=100.0)

class ShotClassification(EmbeddedDocument):
    """Shot classification results"""
    predicted_shot = fields.StringField(required=True)
    confidence = fields.FloatField(min_value=0.0, max_value=1.0, required=True)
    
    # All possible shots with their probabilities
    shot_probabilities = fields.DictField(default=dict)
    
    # Shot category - updated to match shot standards
    shot_category = fields.StringField(
        choices=[
            'Front_Foot', 'Back_Foot', 'Neutral', 'Other'
        ]
    )
    
    # Shot characteristics
    shot_power = fields.StringField(choices=['Defensive', 'Moderate', 'Aggressive'])
    shot_direction = fields.StringField(
        choices=[
            'Straight', 'Off_Side', 'Leg_Side', 'Square'
        ]
    )

class TechniqueScores(EmbeddedDocument):
    """Detailed technique scoring"""
    technique_score = fields.FloatField(min_value=0.0, max_value=100.0, required=True)
    balance_score = fields.FloatField(min_value=0.0, max_value=100.0, required=True)
    timing_score = fields.FloatField(min_value=0.0, max_value=100.0, required=True)
    power_score = fields.FloatField(min_value=0.0, max_value=100.0, required=True)
    accuracy_score = fields.FloatField(min_value=0.0, max_value=100.0, required=True)
    
    # Component scores
    stance_score = fields.FloatField(min_value=0.0, max_value=100.0)
    footwork_score = fields.FloatField(min_value=0.0, max_value=100.0)
    bat_swing_score = fields.FloatField(min_value=0.0, max_value=100.0)
    follow_through_score = fields.FloatField(min_value=0.0, max_value=100.0)
    head_position_score = fields.FloatField(min_value=0.0, max_value=100.0)
    
    # Overall rating
    overall_rating = fields.StringField(
        choices=['Excellent', 'Good', 'Average', 'Below Average', 'Poor']
    )

class ProcessingMetadata(EmbeddedDocument):
    """Processing and analysis metadata"""
    processing_time = fields.FloatField()  # in seconds
    model_version = fields.StringField()
    algorithm_version = fields.StringField()
    image_quality = fields.StringField(choices=['High', 'Medium', 'Low'])
    resolution = fields.StringField()
    file_size = fields.IntField()  # in bytes
    pose_detection_time = fields.FloatField()
    classification_time = fields.FloatField()
    analysis_time = fields.FloatField()

class Analysis(Document):
    """Main analysis document containing all cricket shot analysis data"""
    
    # Basic information
    user = fields.ReferenceField('User', required=True)
    title = fields.StringField(max_length=200)
    description = fields.StringField(max_length=1000)
    
    # File information
    original_filename = fields.StringField(required=True)
    file_path = fields.StringField(required=True)
    file_url = fields.StringField()  # For S3 or external storage
    file_type = fields.StringField(choices=['image', 'video'], required=True)
    file_size = fields.IntField()
    
    # Async processing
    task_id = fields.StringField()  # Celery task ID for async processing
    
    # Analysis results
    pose_data = fields.EmbeddedDocumentField(PoseData)
    angle_analysis = fields.EmbeddedDocumentField(AngleAnalysis)
    shot_classification = fields.EmbeddedDocumentField(ShotClassification)
    technique_scores = fields.EmbeddedDocumentField(TechniqueScores)
    
    # Overall analysis
    overall_score = fields.FloatField(min_value=0.0, max_value=100.0)
    analysis_summary = fields.StringField(max_length=2000)
    
    # Status and workflow
    status = fields.StringField(
        choices=['pending', 'processing', 'completed', 'failed', 'deleted'],
        default='pending'
    )
    processing_stage = fields.StringField(
        choices=[
            'uploaded', 'pose_detection', 'angle_calculation',
            'shot_classification', 'scoring', 'feedback_generation', 'completed'
        ],
        default='uploaded'
    )
    
    # Error handling
    error_message = fields.StringField()
    retry_count = fields.IntField(default=0, max_value=3)
    
    # Metadata
    processing_metadata = fields.EmbeddedDocumentField(ProcessingMetadata)
    
    # User interaction
    is_favorite = fields.BooleanField(default=False)
    is_shared = fields.BooleanField(default=False)
    share_token = fields.StringField()
    view_count = fields.IntField(default=0)
    
    # Feedback and improvement
    user_feedback = fields.StringField(
        choices=['helpful', 'somewhat_helpful', 'not_helpful']
    )
    user_rating = fields.IntField(min_value=1, max_value=5)
    user_notes = fields.StringField(max_length=1000)
    
    # Timestamps
    created_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    updated_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    processed_at = fields.DateTimeField()
    last_viewed = fields.DateTimeField()
    
    # AI-generated feedback reference
    feedback = fields.ReferenceField('Feedback')

    # Gemini AI intelligent feedback (new)
    gemini_feedback = fields.DictField(default=None)
    gemini_generated_at = fields.DateTimeField()
    gemini_feedback_version = fields.StringField(default='2.0')

    meta = {
        'collection': 'analyses',
        'indexes': [
            'user',
            'created_at',
            'status',
            'overall_score',
            ('user', 'created_at'),
            ('user', 'status'),
            ('status', 'created_at'),
            'share_token'
        ]
    }
    
    def __repr__(self):
        return f'<Analysis {self.id} by {self.user.username if self.user else "Unknown"}>'
    
    def update_status(self, status, stage=None, error=None):
        """Update analysis status and stage"""
        self.status = status
        if stage:
            self.processing_stage = stage
        if error:
            self.error_message = error
        if status == 'completed':
            self.processed_at = datetime.datetime.utcnow()
        self.updated_at = datetime.datetime.utcnow()
        self.save()
    
    def calculate_overall_score(self):
        """Calculate overall score from technique scores"""
        if not self.technique_scores:
            return 0.0
        
        scores = self.technique_scores
        
        # Weighted average of different aspects
        overall = (
            scores.technique_score * 0.25 +
            scores.balance_score * 0.20 +
            scores.timing_score * 0.20 +
            scores.power_score * 0.20 +
            scores.accuracy_score * 0.15
        )
        
        self.overall_score = round(overall, 2)
        return self.overall_score
    
    def get_improvement_suggestions(self):
        """
        DEPRECATED: Hardcoded suggestions removed
        Use Gemini AI feedback instead via /api/analysis/{id}/gemini-feedback
        """
        # Return empty list - use Gemini AI for intelligent suggestions
        return []
    
    def increment_view_count(self):
        """Increment view count and update last viewed"""
        self.view_count += 1
        self.last_viewed = datetime.datetime.utcnow()
        self.save()
    
    def to_dict(self, include_detailed=False):
        """Convert analysis to dictionary"""
        data = {
            'id': str(self.id),
            'title': self.title,
            'description': self.description,
            'file_type': self.file_type,
            'status': self.status,
            'overall_score': self.overall_score,
            'is_favorite': self.is_favorite,
            'view_count': self.view_count,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'processed_at': self.processed_at.isoformat() if self.processed_at else None,
        }
        
        if self.shot_classification:
            data['shot_classification'] = {
                'predicted_shot': self.shot_classification.predicted_shot,
                'confidence': self.shot_classification.confidence,
                'shot_category': self.shot_classification.shot_category
            }
        
        if self.technique_scores:
            data['technique_scores'] = {
                'technique_score': self.technique_scores.technique_score,
                'balance_score': self.technique_scores.balance_score,
                'timing_score': self.technique_scores.timing_score,
                'power_score': self.technique_scores.power_score,
                'accuracy_score': self.technique_scores.accuracy_score,
                'overall_rating': self.technique_scores.overall_rating
            }
        
        if include_detailed:
            if self.pose_data:
                data['pose_data'] = self.pose_data.to_mongo()
            if self.angle_analysis:
                data['angle_analysis'] = self.angle_analysis.to_mongo()
            if self.processing_metadata:
                data['processing_metadata'] = self.processing_metadata.to_mongo()
            
            data.update({
                'file_path': self.file_path,
                'file_url': self.file_url,
                'analysis_summary': self.analysis_summary,
                'improvement_suggestions': self.get_improvement_suggestions()
            })
        
        return data
    
    @classmethod
    def get_user_analyses(cls, user, limit=20, skip=0, status_filter=None):
        """Get analyses for a specific user"""
        query = cls.objects(user=user)
        
        if status_filter:
            query = query.filter(status=status_filter)
        
        return query.order_by('-created_at').skip(skip).limit(limit)
    
    @classmethod
    def get_user_stats(cls, user):
        """Get analysis statistics for a user"""
        total = cls.objects(user=user).count()
        completed = cls.objects(user=user, status='completed').count()
        favorites = cls.objects(user=user, is_favorite=True).count()
        
        # Average scores
        completed_analyses = cls.objects(user=user, status='completed')
        
        if completed > 0:
            avg_score = sum(a.overall_score or 0 for a in completed_analyses) / completed
            
            # Get most common shot type
            shot_types = [a.shot_classification.predicted_shot 
                         for a in completed_analyses 
                         if a.shot_classification]
            most_common_shot = max(set(shot_types), key=shot_types.count) if shot_types else None
        else:
            avg_score = 0
            most_common_shot = None
        
        return {
            'total_analyses': total,
            'completed_analyses': completed,
            'favorite_analyses': favorites,
            'average_score': round(avg_score, 2),
            'most_common_shot': most_common_shot
        }
    
    def save(self, *args, **kwargs):
        """Override save to update timestamp"""
        self.updated_at = datetime.datetime.utcnow()
        return super().save(*args, **kwargs)