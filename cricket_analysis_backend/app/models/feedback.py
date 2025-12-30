"""
Feedback Model for AI-generated coaching recommendations
"""

import datetime
from mongoengine import Document, EmbeddedDocument, fields

class ImprovementSuggestion(EmbeddedDocument):
    """Individual improvement suggestion"""
    category = fields.StringField(
        required=True,
        choices=[
            'Stance', 'Footwork', 'Bat_Swing', 'Balance', 'Timing',
            'Follow_Through', 'Head_Position', 'Body_Alignment'
        ]
    )
    priority = fields.StringField(
        choices=['High', 'Medium', 'Low'],
        default='Medium'
    )
    suggestion = fields.StringField(required=True, max_length=500)
    drill_recommendation = fields.StringField(max_length=300)
    expected_improvement = fields.StringField(max_length=200)

class TechnicalAnalysis(EmbeddedDocument):
    """Detailed technical analysis breakdown"""
    # Positive aspects
    strengths = fields.ListField(fields.StringField(), default=list)
    well_executed_aspects = fields.ListField(fields.StringField(), default=list)
    
    # Areas for improvement
    weaknesses = fields.ListField(fields.StringField(), default=list)
    critical_issues = fields.ListField(fields.StringField(), default=list)
    
    # Specific measurements vs standards
    angle_deviations = fields.DictField(default=dict)  # Angle name -> deviation in degrees
    timing_analysis = fields.StringField(max_length=300)
    balance_analysis = fields.StringField(max_length=300)
    power_generation_analysis = fields.StringField(max_length=300)

class ProgressTracking(EmbeddedDocument):
    """Progress tracking information"""
    previous_scores = fields.ListField(fields.FloatField(), default=list)
    improvement_trend = fields.StringField(
        choices=['Improving', 'Stable', 'Declining', 'Insufficient_Data'],
        default='Insufficient_Data'
    )
    improvement_rate = fields.FloatField(default=0.0)  # Points per analysis
    consistency_score = fields.FloatField(min_value=0.0, max_value=100.0, default=50.0)
    areas_of_progress = fields.ListField(fields.StringField(), default=list)
    areas_needing_work = fields.ListField(fields.StringField(), default=list)

class PersonalizedRecommendations(EmbeddedDocument):
    """Personalized recommendations based on user profile"""
    skill_level_specific = fields.ListField(fields.StringField(), default=list)
    position_specific = fields.ListField(fields.StringField(), default=list)  # Based on batting position
    goal_oriented = fields.ListField(fields.StringField(), default=list)  # Based on user goals
    short_term_focus = fields.ListField(fields.StringField(), default=list)  # Next 1-2 weeks
    long_term_goals = fields.ListField(fields.StringField(), default=list)  # Next 3-6 months

class Feedback(Document):
    """AI-generated feedback and coaching recommendations"""
    
    # Reference to analysis
    analysis = fields.ReferenceField('Analysis', required=True, unique=True)
    user = fields.ReferenceField('User', required=True)
    
    # Overall feedback
    overall_assessment = fields.StringField(required=True, max_length=1000)
    key_takeaways = fields.ListField(fields.StringField(), default=list)
    
    # Detailed technical analysis
    technical_analysis = fields.EmbeddedDocumentField(TechnicalAnalysis)
    
    # Specific improvement suggestions
    improvement_suggestions = fields.ListField(
        fields.EmbeddedDocumentField(ImprovementSuggestion),
        default=list
    )
    
    # Progress tracking
    progress_tracking = fields.EmbeddedDocumentField(ProgressTracking)
    
    # Personalized recommendations
    personalized_recommendations = fields.EmbeddedDocumentField(PersonalizedRecommendations)
    
    # Practice recommendations
    recommended_drills = fields.ListField(fields.StringField(), default=list)
    practice_frequency = fields.StringField(max_length=200)
    focus_areas = fields.ListField(fields.StringField(), default=list)
    
    # Motivational content
    positive_reinforcement = fields.ListField(fields.StringField(), default=list)
    encouragement_message = fields.StringField(max_length=300)
    milestone_achievements = fields.ListField(fields.StringField(), default=list)
    
    # Comparison and benchmarking
    peer_comparison = fields.StringField(max_length=200)  # How they compare to similar players
    professional_comparison = fields.StringField(max_length=200)  # Comparison to professional standards
    improvement_potential = fields.StringField(max_length=200)
    
    # Angle-by-angle feedback
    angle_feedback = fields.DictField(default=dict)  # Detailed angle comparisons
    
    # Feedback quality metrics
    confidence_score = fields.FloatField(min_value=0.0, max_value=1.0, default=0.8)
    completeness_score = fields.FloatField(min_value=0.0, max_value=1.0, default=0.8)
    
    # User interaction
    user_rating = fields.IntField(min_value=1, max_value=5)  # User's rating of feedback quality
    user_found_helpful = fields.BooleanField()
    user_comments = fields.StringField(max_length=500)
    
    # Metadata
    feedback_version = fields.StringField(default='1.0')
    ai_model_version = fields.StringField()
    generation_time = fields.FloatField()  # Time taken to generate feedback
    
    # Timestamps
    created_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    updated_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    last_accessed = fields.DateTimeField()
    
    meta = {
        'collection': 'feedback',
        'indexes': [
            'analysis',
            'user',
            'created_at',
            'user_rating',
            ('user', 'created_at')
        ]
    }
    
    def __repr__(self):
        return f'<Feedback for Analysis {self.analysis.id}>'
    
    def get_priority_suggestions(self, limit=3):
        """Get top priority improvement suggestions"""
        if not self.improvement_suggestions:
            return []
        
        # Sort by priority (High > Medium > Low)
        priority_order = {'High': 3, 'Medium': 2, 'Low': 1}
        sorted_suggestions = sorted(
            self.improvement_suggestions,
            key=lambda x: priority_order.get(x.priority, 0),
            reverse=True
        )
        
        return sorted_suggestions[:limit]
    
    def get_actionable_items(self):
        """Get specific actionable items for the user"""
        actionable = []
        
        # Add high priority suggestions
        for suggestion in self.get_priority_suggestions():
            if suggestion.drill_recommendation:
                actionable.append({
                    'type': 'drill',
                    'category': suggestion.category,
                    'action': suggestion.drill_recommendation,
                    'priority': suggestion.priority
                })
        
        # Add focus areas as actionable items
        for area in self.focus_areas[:3]:  # Top 3 focus areas
            actionable.append({
                'type': 'focus',
                'category': 'general',
                'action': f"Focus on improving {area}",
                'priority': 'Medium'
            })
        
        return actionable
    
    def update_user_feedback(self, rating, helpful, comments=None):
        """Update feedback with user's response"""
        self.user_rating = rating
        self.user_found_helpful = helpful
        if comments:
            self.user_comments = comments
        self.last_accessed = datetime.datetime.utcnow()
        self.updated_at = datetime.datetime.utcnow()
        self.save()
    
    def calculate_effectiveness_score(self):
        """Calculate how effective this feedback was based on user interaction"""
        if not self.user_rating:
            return None
        
        # Base score from user rating (1-5 -> 0-100)
        base_score = (self.user_rating - 1) * 25
        
        # Bonus for finding it helpful
        helpful_bonus = 10 if self.user_found_helpful else 0
        
        # Bonus for providing comments (shows engagement)
        engagement_bonus = 5 if self.user_comments else 0
        
        effectiveness = min(100, base_score + helpful_bonus + engagement_bonus)
        return effectiveness
    
    def to_dict(self, include_detailed=False, simplified=False):
        """Convert feedback to dictionary"""
        
        # Simplified version - only angle feedback and essential info
        if simplified:
            return {
                'id': str(self.id),
                'angle_feedback': self.angle_feedback,
                'encouragement_message': self.encouragement_message,
                'created_at': self.created_at.isoformat() if self.created_at else None
            }
        
        # Standard version with all old fields for backward compatibility
        data = {
            'id': str(self.id),
            'overall_assessment': self.overall_assessment,
            'key_takeaways': self.key_takeaways,
            'focus_areas': self.focus_areas,
            'encouragement_message': self.encouragement_message,
            'confidence_score': self.confidence_score,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'priority_suggestions': [
                {
                    'category': s.category,
                    'priority': s.priority,
                    'suggestion': s.suggestion,
                    'drill_recommendation': s.drill_recommendation
                }
                for s in self.get_priority_suggestions()
            ],
            'actionable_items': self.get_actionable_items(),
            'angle_feedback': self.angle_feedback
        }
        
        if include_detailed:
            data.update({
                'technical_analysis': self.technical_analysis.to_mongo() if self.technical_analysis else None,
                'improvement_suggestions': [s.to_mongo() for s in self.improvement_suggestions],
                'progress_tracking': self.progress_tracking.to_mongo() if self.progress_tracking else None,
                'personalized_recommendations': self.personalized_recommendations.to_mongo() if self.personalized_recommendations else None,
                'recommended_drills': self.recommended_drills,
                'positive_reinforcement': self.positive_reinforcement,
                'peer_comparison': self.peer_comparison,
                'professional_comparison': self.professional_comparison,
                'user_rating': self.user_rating,
                'user_found_helpful': self.user_found_helpful,
                'effectiveness_score': self.calculate_effectiveness_score()
            })
        
        return data
    
    @classmethod
    def get_user_feedback_history(cls, user, limit=10):
        """Get feedback history for a user"""
        return cls.objects(user=user).order_by('-created_at').limit(limit)
    
    @classmethod
    def get_avg_user_rating(cls, user=None):
        """Get average user rating for feedback"""
        query = cls.objects(user_rating__exists=True)
        if user:
            query = query.filter(user=user)
        
        feedback_list = list(query)
        if not feedback_list:
            return None
        
        total_rating = sum(f.user_rating for f in feedback_list)
        return round(total_rating / len(feedback_list), 2)
    
    def save(self, *args, **kwargs):
        """Override save to update timestamp"""
        self.updated_at = datetime.datetime.utcnow()
        return super().save(*args, **kwargs)