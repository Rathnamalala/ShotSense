"""
Shot and Shot Standards Models
"""

import datetime
from mongoengine import Document, EmbeddedDocument, fields

class AngleRange(EmbeddedDocument):
    """Acceptable angle range for a body part"""
    min_angle = fields.FloatField(required=True)
    max_angle = fields.FloatField(required=True)
    ideal_angle = fields.FloatField(required=True)
    tolerance = fields.FloatField(default=5.0)  # degrees
    
    def is_within_range(self, angle):
        """Check if angle is within acceptable range"""
        return self.min_angle <= angle <= self.max_angle
    
    def get_score(self, angle):
        """Get score (0-100) based on how close angle is to ideal"""
        if not self.is_within_range(angle):
            return 0.0
        
        deviation = abs(angle - self.ideal_angle)
        if deviation <= self.tolerance:
            return 100.0
        
        # Linear decrease based on deviation
        max_deviation = max(
            abs(self.max_angle - self.ideal_angle),
            abs(self.min_angle - self.ideal_angle)
        )
        score = 100.0 * (1 - (deviation - self.tolerance) / (max_deviation - self.tolerance))
        return max(0.0, min(100.0, score))

class TechniqueStandard(EmbeddedDocument):
    """Standard technique parameters for a shot"""
    # Stance parameters
    stance_width = fields.EmbeddedDocumentField(AngleRange)  # Distance between feet
    weight_distribution = fields.FloatField(default=0.0)  # -1 (back foot) to 1 (front foot)
    
    # Upper body angles
    shoulder_alignment = fields.EmbeddedDocumentField(AngleRange)
    elbow_position = fields.EmbeddedDocumentField(AngleRange)
    bat_angle = fields.EmbeddedDocumentField(AngleRange)
    head_position = fields.EmbeddedDocumentField(AngleRange)
    
    # Lower body angles
    knee_bend = fields.EmbeddedDocumentField(AngleRange)
    hip_rotation = fields.EmbeddedDocumentField(AngleRange)
    foot_positioning = fields.EmbeddedDocumentField(AngleRange)
    
    # Timing and movement
    backswing_angle = fields.EmbeddedDocumentField(AngleRange)
    follow_through_angle = fields.EmbeddedDocumentField(AngleRange)
    
    # Contact point (relative to body)
    contact_point_x = fields.FloatField()  # Lateral position
    contact_point_y = fields.FloatField()  # Forward/backward position
    contact_point_z = fields.FloatField()  # Height

class CoachingTips(EmbeddedDocument):
    """Coaching tips and common mistakes for a shot"""
    key_points = fields.ListField(fields.StringField(), default=list)
    common_mistakes = fields.ListField(fields.StringField(), default=list)
    practice_drills = fields.ListField(fields.StringField(), default=list)
    video_references = fields.ListField(fields.StringField(), default=list)
    difficulty_level = fields.IntField(min_value=1, max_value=10, default=5)

class ShotStandard(Document):
    """Standard parameters and expectations for different cricket shots"""
    
    # Basic information
    shot_name = fields.StringField(required=True, unique=True)
    shot_category = fields.StringField(
        required=True,
        choices=[
            'Drive', 'Cut', 'Pull', 'Sweep', 'Defense',
            'Leg_Side', 'Loft', 'Other'
        ]
    )
    
    # Shot characteristics
    shot_type = fields.StringField(
        choices=['Front_Foot', 'Back_Foot', 'Neutral'],
        required=True
    )
    shot_power = fields.StringField(
        choices=['Defensive', 'Moderate', 'Aggressive'],
        required=True
    )
    shot_direction = fields.StringField(
        choices=[
            'Straight', 'Off_Side', 'Leg_Side', 'Behind_Square',
            'Square', 'Fine', 'Backward'
        ],
        required=True
    )
    
    # Technical standards
    technique_standard = fields.EmbeddedDocumentField(TechniqueStandard, required=True)
    
    # Coaching information
    coaching_tips = fields.EmbeddedDocumentField(CoachingTips)
    
    # Difficulty and prerequisites
    difficulty_level = fields.IntField(min_value=1, max_value=10, default=5)
    prerequisite_shots = fields.ListField(fields.StringField(), default=list)
    suitable_for_levels = fields.ListField(
        fields.StringField(choices=['Beginner', 'Intermediate', 'Advanced', 'Professional']),
        default=['Intermediate', 'Advanced']
    )
    
    # Scoring weights (how important each aspect is for this shot)
    scoring_weights = fields.DictField(default={
        'stance': 0.20,
        'footwork': 0.20,
        'bat_swing': 0.25,
        'balance': 0.15,
        'timing': 0.10,
        'follow_through': 0.10
    })
    
    # Metadata
    description = fields.StringField(max_length=1000)
    created_by = fields.StringField()  # Coach or expert who defined this standard
    version = fields.StringField(default='1.0')
    is_active = fields.BooleanField(default=True)
    
    # Timestamps
    created_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    updated_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    
    meta = {
        'collection': 'shot_standards',
        'indexes': [
            'shot_name',
            'shot_category',
            'difficulty_level',
            'is_active'
        ]
    }
    
    def __repr__(self):
        return f'<ShotStandard {self.shot_name}>'
    
    def evaluate_technique(self, analysis_data):
        """Evaluate a player's technique against this standard"""
        if not analysis_data or not self.technique_standard:
            return {'overall_score': 0, 'component_scores': {}}
        
        component_scores = {}
        
        # Extract angle data from analysis
        angles = analysis_data.get('angle_analysis', {})
        pose_data = analysis_data.get('pose_data', {})
        
        # Evaluate each component
        if self.technique_standard.shoulder_alignment and angles.get('left_shoulder_angle'):
            component_scores['shoulder_alignment'] = self.technique_standard.shoulder_alignment.get_score(
                angles['left_shoulder_angle']
            )
        
        if self.technique_standard.elbow_position and angles.get('left_elbow_angle'):
            component_scores['elbow_position'] = self.technique_standard.elbow_position.get_score(
                angles['left_elbow_angle']
            )
        
        if self.technique_standard.knee_bend and angles.get('left_knee_angle'):
            component_scores['knee_bend'] = self.technique_standard.knee_bend.get_score(
                angles['left_knee_angle']
            )
        
        # Calculate weighted overall score
        total_weight = 0
        weighted_score = 0
        
        for component, score in component_scores.items():
            weight = self.scoring_weights.get(component, 0.1)
            weighted_score += score * weight
            total_weight += weight
        
        overall_score = weighted_score / total_weight if total_weight > 0 else 0
        
        return {
            'overall_score': round(overall_score, 2),
            'component_scores': component_scores,
            'shot_standard': self.shot_name
        }
    
    def get_feedback_for_score(self, component_scores):
        """Generate feedback based on component scores"""
        feedback = []
        
        for component, score in component_scores.items():
            if score < 50:
                if component == 'shoulder_alignment':
                    feedback.append("Focus on keeping your shoulders aligned and level during the shot")
                elif component == 'elbow_position':
                    feedback.append("Work on maintaining proper elbow position and height")
                elif component == 'knee_bend':
                    feedback.append("Improve your knee bend and lower body stability")
        
        # Add shot-specific tips
        if self.coaching_tips and self.coaching_tips.key_points:
            feedback.extend(self.coaching_tips.key_points[:3])  # Add top 3 key points
        
        return feedback
    
    def to_dict(self):
        """Convert to dictionary"""
        return {
            'id': str(self.id),
            'shot_name': self.shot_name,
            'shot_category': self.shot_category,
            'shot_type': self.shot_type,
            'shot_power': self.shot_power,
            'shot_direction': self.shot_direction,
            'difficulty_level': self.difficulty_level,
            'suitable_for_levels': self.suitable_for_levels,
            'description': self.description,
            'coaching_tips': self.coaching_tips.to_mongo() if self.coaching_tips else None,
            'created_at': self.created_at.isoformat() if self.created_at else None
        }
    
    @classmethod
    def get_by_category(cls, category):
        """Get all shots in a category"""
        return cls.objects(shot_category=category, is_active=True)
    
    @classmethod
    def get_for_level(cls, level):
        """Get shots suitable for a player level"""
        return cls.objects(suitable_for_levels=level, is_active=True)
    
    def save(self, *args, **kwargs):
        """Override save to update timestamp"""
        self.updated_at = datetime.datetime.utcnow()
        return super().save(*args, **kwargs)

class Shot(Document):
    """Individual shot instance/attempt by a user"""
    
    # Reference to the analysis
    analysis = fields.ReferenceField('Analysis', required=True)
    
    # Shot identification
    shot_standard = fields.ReferenceField(ShotStandard)
    shot_name = fields.StringField(required=True)
    confidence = fields.FloatField(min_value=0.0, max_value=1.0)
    
    # Performance metrics
    execution_score = fields.FloatField(min_value=0.0, max_value=100.0)
    technique_score = fields.FloatField(min_value=0.0, max_value=100.0)
    
    # Comparison with standard
    deviations = fields.DictField()  # Deviations from ideal technique
    strengths = fields.ListField(fields.StringField())
    weaknesses = fields.ListField(fields.StringField())
    
    # User context
    practice_session = fields.StringField()  # Practice session identifier
    match_context = fields.StringField()  # Match or practice context
    conditions = fields.DictField()  # Playing conditions, pitch type, etc.
    
    # Metadata
    created_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    
    meta = {
        'collection': 'shots',
        'indexes': [
            'analysis',
            'shot_name',
            'created_at',
            'execution_score'
        ]
    }
    
    def __repr__(self):
        return f'<Shot {self.shot_name} (Score: {self.execution_score})>'
    
    def compare_with_standard(self):
        """Compare this shot with the standard technique"""
        if not self.shot_standard or not self.analysis:
            return None
        
        # Get analysis data
        analysis_data = {
            'angle_analysis': self.analysis.angle_analysis.to_mongo() if self.analysis.angle_analysis else {},
            'pose_data': self.analysis.pose_data.to_mongo() if self.analysis.pose_data else {}
        }
        
        # Evaluate against standard
        evaluation = self.shot_standard.evaluate_technique(analysis_data)
        
        # Update this shot's scores
        self.execution_score = evaluation['overall_score']
        self.technique_score = evaluation['overall_score']  # For now, same as execution
        
        # Store deviations
        self.deviations = evaluation['component_scores']
        
        return evaluation
    
    def to_dict(self):
        """Convert to dictionary"""
        return {
            'id': str(self.id),
            'shot_name': self.shot_name,
            'confidence': self.confidence,
            'execution_score': self.execution_score,
            'technique_score': self.technique_score,
            'strengths': self.strengths,
            'weaknesses': self.weaknesses,
            'deviations': self.deviations,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'shot_standard_id': str(self.shot_standard.id) if self.shot_standard else None
        }